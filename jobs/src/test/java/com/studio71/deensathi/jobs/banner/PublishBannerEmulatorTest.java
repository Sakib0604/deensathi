package com.studio71.deensathi.jobs.banner;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.EmulatorFirestore;
import com.studio71.deensathi.jobs.google.FakeRemoteConfig;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import tools.jackson.databind.json.JsonMapper;

/** The whole job, with the Firestore emulator (firebase/test/run.sh). */
@EnabledIfEnvironmentVariable(named = "FIRESTORE_EMULATOR_HOST", matches = ".+")
class PublishBannerEmulatorTest {
    private static final String REQUEST = "admin/banner";

    private final JsonMapper json = JsonMapper.builder().build();
    private final EmulatorFirestore db = new EmulatorFirestore(json);
    private final FakeRemoteConfig remote = new FakeRemoteConfig(json);
    private final PublishBanner job =
            new PublishBanner(db.firestore, remote.client(), json, BannerCheckTest.TODAY);

    @BeforeEach
    void clear() throws Exception {
        db.clear();
    }

    @AfterEach
    void stop() {
        remote.close();
    }

    private void queue(Map<String, Object> changes) {
        var fields = new HashMap<>(BannerCheckTest.request(changes));
        fields.putAll(Map.of("state", "queued", "byUid", "boss", "at", Instant.now()));
        db.write(REQUEST, fields);
    }

    private String published() {
        return remote.template.at("/parameters/announcement_banner/defaultValue/value").asString();
    }

    @Test
    void publishesOnceAndTakesItAway() {
        job.run(false);
        queue(Map.of());
        job.run(true);
        assertThat(remote.version).isEqualTo(1);
        assertThat(db.field(REQUEST, "state")).isEqualTo("queued");

        remote.beforePublishing = () -> assertThat(db.field(REQUEST, "state")).isEqualTo("publishing");
        job.run(false);
        assertThat(json.readTree(published()).path("bn").asString()).isEqualTo("ঈদ মোবারক");
        assertThat(db.field(REQUEST, "state")).isEqualTo("published");
        assertThat(db.field("admin/bannerLive", "until")).isEqualTo("2027-01-20");
        job.run(false);
        assertThat(remote.version).isEqualTo(2);

        queue(Map.of("bn", "", "en", "", "until", ""));
        job.run(false);
        assertThat(published()).isEqualTo("{}");
        assertThat(db.field("admin/bannerLive", "bn")).isEqualTo("");
    }

    @Test
    void aBadOneIsRefusedAndSaysWhy() {
        queue(Map.of("until", "2027-01-01"));
        assertThatThrownBy(() -> job.run(false)).isInstanceOf(JobFailure.class);
        assertThat(db.field(REQUEST, "state")).isEqualTo("refused");
        assertThat(db.field(REQUEST, "refusal")).asString().contains("last day is over");
        assertThat(remote.version).isEqualTo(1);
    }

    @Test
    void aWithdrawalBeforePublishingWinsAndOthersChangesStay() {
        queue(Map.of());
        remote.meanwhile = () -> db.write(REQUEST, Map.of("state", "withdrawn"));
        job.run(false);
        assertThat(remote.version).isEqualTo(1);

        remote.template.putObject("parameters").putObject("theirs").putObject("defaultValue").put("value", "x");
        queue(Map.of());
        job.run(false);
        assertThat(remote.template.at("/parameters/theirs/defaultValue/value").asString()).isEqualTo("x");
    }

    @Test
    void whenGoogleRefusesTheNextRunFinishes() {
        queue(Map.of());
        remote.refuses = true;
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("bad condition");
        assertThat(db.field(REQUEST, "state")).isEqualTo("publishing");
        remote.refuses = false;
        job.run(false);
        assertThat(db.field(REQUEST, "state")).isEqualTo("published");
    }
}
