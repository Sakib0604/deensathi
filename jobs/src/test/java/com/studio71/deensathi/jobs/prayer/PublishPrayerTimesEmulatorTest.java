package com.studio71.deensathi.jobs.prayer;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.EmulatorFirestore;
import com.studio71.deensathi.jobs.google.FakeRemoteConfig;
import com.studio71.deensathi.jobs.google.Firestore.Doc;
import java.util.HashMap;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import tools.jackson.databind.json.JsonMapper;

/** The whole job, with the Firestore emulator (firebase/test/run.sh). */
@EnabledIfEnvironmentVariable(named = "FIRESTORE_EMULATOR_HOST", matches = ".+")
class PublishPrayerTimesEmulatorTest {
    private final JsonMapper json = JsonMapper.builder().build();
    private final EmulatorFirestore db = new EmulatorFirestore(json);
    private final FakeRemoteConfig remote = new FakeRemoteConfig(json);
    private final PublishPrayerTimes job =
            new PublishPrayerTimes(db.firestore, remote.client(), json, PrayerDraftCheckTest.TODAY);

    @BeforeEach
    void clear() throws Exception {
        db.clear();
    }

    @AfterEach
    void stop() {
        remote.close();
    }

    private void draft(String id, String state, Map<String, Object> offsets, String start) {
        var draft = new HashMap<>(PrayerDraftCheckTest.draft(offsets, start));
        draft.put("state", state);
        draft.put("draftId", id);
        db.write("admin/prayerTimes", draft);
    }

    private String value(String key) {
        return remote.template.path("parameters").path(key).path("defaultValue").path("value").asString();
    }

    @Test
    void onlyAnApprovedDraftIsPublishedAndOnce() {
        for (var state : new String[] {"draft", "rejected", "withdrawn", "published", "refused"}) {
            draft("d1", state, Map.of("dhaka", Map.of("fajr", 1L)), "");
            job.run(false);
            assertThat(remote.version).as(state).isEqualTo(1);
        }
        remote.template.putObject("parameters").putObject("theirs").putObject("defaultValue").put("value", "x");
        draft("d1", "approved", Map.of("dhaka", Map.of("maghrib", 2L, "fajr", -1L)), "2027-02-09");
        job.run(true);
        assertThat(remote.version).isEqualTo(1);
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("approved");

        job.run(false);
        assertThat(remote.version).isEqualTo(2);
        assertThat(value("district_offsets")).isEqualTo("{\"dhaka\":{\"fajr\":-1,\"maghrib\":2}}");
        assertThat(value("ramadan_start_bd")).isEqualTo("2027-02-09");
        assertThat(value("theirs")).isEqualTo("x");
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("published");
        assertThat(db.field("admin/prayerTimesLive", "previous")).isNull();
        var first = db.field("admin/prayerTimesLive", "values");
        job.run(false);
        assertThat(remote.version).isEqualTo(2);

        // The way back: the old values stay readable, and empty ones clear.
        draft("d2", "approved", Map.of(), "");
        job.run(false);
        assertThat(value("district_offsets")).isEqualTo("{}");
        assertThat(value("ramadan_start_bd")).isEmpty();
        assertThat(db.field("admin/prayerTimesLive", "previous")).isEqualTo(first);
        // The same again keeps the way back.
        draft("d3", "approved", Map.of(), "");
        job.run(false);
        assertThat(db.field("admin/prayerTimesLive", "previous")).isEqualTo(first);
    }

    @Test
    void aBadDraftIsRefusedAndSaysWhy() {
        draft("d1", "approved", Map.of("dhaka", Map.of("fajr", 30L)), "");
        assertThatThrownBy(() -> job.run(false)).isInstanceOf(JobFailure.class);
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("refused");
        assertThat(db.field("admin/prayerTimes", "refusal")).asString().contains("dhaka");
        assertThat(remote.version).isEqualTo(1);
        assertThat(db.firestore.get("admin/prayerTimesLive")).isEmpty();
    }

    @Test
    void whenGoogleRefusesTheNextRunFinishes() {
        draft("d1", "approved", Map.of("dhaka", Map.of("fajr", 1L)), "");
        remote.refuses = true;
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("bad condition");
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("publishing");
        assertThat(db.firestore.get("admin/prayerTimesLive")).isEmpty();
        remote.refuses = false;
        job.run(false);
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("published");
    }

    @Test
    void aWithdrawalThatCameFirstWins() {
        draft("d1", "approved", Map.of("dhaka", Map.of("fajr", 1L)), "");
        remote.meanwhile = () -> db.write("admin/prayerTimes", Map.of("state", "withdrawn"));
        job.run(false);
        assertThat(remote.version).isEqualTo(1);
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("withdrawn");
    }

    @Test
    void aNewDraftSentWhilePublishingIsKept() {
        draft("d1", "approved", Map.of("dhaka", Map.of("fajr", 1L)), "");
        remote.beforePublishing = () -> draft("d2", "draft", Map.of(), "");
        job.run(false);
        assertThat(value("district_offsets")).contains("dhaka");
        assertThat(db.firestore.get("admin/prayerTimesLive").map(Doc::data)).isPresent();
        assertThat(db.field("admin/prayerTimes", "draftId")).isEqualTo("d2");
        assertThat(db.field("admin/prayerTimes", "state")).isEqualTo("draft");
    }
}
