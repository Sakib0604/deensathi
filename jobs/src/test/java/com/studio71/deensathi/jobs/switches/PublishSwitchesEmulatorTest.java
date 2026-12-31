package com.studio71.deensathi.jobs.switches;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.EmulatorFirestore;
import com.studio71.deensathi.jobs.google.FakeRemoteConfig;
import com.studio71.deensathi.jobs.google.Firestore;
import java.time.Instant;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;

/** The whole job, with the Firestore emulator (firebase/test/run.sh). */
@EnabledIfEnvironmentVariable(named = "FIRESTORE_EMULATOR_HOST", matches = ".+")
class PublishSwitchesEmulatorTest {
    private final EmulatorFirestore db = new EmulatorFirestore(SwitchTemplateTest.json);
    private final Firestore firestore = db.firestore;
    private final FakeRemoteConfig remote = new FakeRemoteConfig(SwitchTemplateTest.json);
    private final PublishSwitches job = new PublishSwitches(
            firestore,
            remote.client(),
            SwitchTemplateTest.catalog,
            new SwitchTemplate(SwitchTemplateTest.catalog, SwitchTemplateTest.APPS, SwitchTemplateTest.json));

    @BeforeEach
    void clear() throws Exception {
        db.clear();
    }

    @AfterEach
    void stop() {
        remote.close();
    }

    private void write(String path, Map<String, Object> fields) {
        db.write(path, fields);
    }

    private void queue(Object values) {
        write("admin/switches", Map.of("values", values, "state", "queued", "byUid", "boss", "at", Instant.now()));
    }

    private Object field(String path, String name) {
        return db.field(path, name);
    }

    private String defaultOf(String key) {
        return remote.template.path("parameters").path(key).path("defaultValue").path("value").asString();
    }

    @Test
    void publishesARequestOnce() {
        job.run(false);
        assertThat(remote.version).isEqualTo(1); // nothing was queued

        queue(SwitchTemplateTest.values(Map.of("feature_group_khatm android", 20, "feature_group_khatm web", 0)));
        job.run(true);
        assertThat(remote.version).isEqualTo(1);
        assertThat(field("admin/switches", "state")).isEqualTo("queued");

        job.run(false);
        assertThat(remote.version).isEqualTo(2);
        assertThat(remote.checks).isEqualTo(1);
        assertThat(field("admin/switches", "state")).isEqualTo("published");
        assertThat(firestore.get("config/flags").orElseThrow().data())
                .isEqualTo(Map.of(
                        "feature_group_khatm", true, "feature_tracker_sync", true, "emergency_online_off", false));
        assertThat(field("admin/switchesLive", "previous")).isNull();

        job.run(false);
        assertThat(remote.version).isEqualTo(2);

        var first = field("admin/switchesLive", "values");
        queue(SwitchTemplateTest.values(Map.of(
                "feature_group_khatm android", 0, "feature_group_khatm web", 0,
                "feature_tracker_sync android", 0, "feature_tracker_sync web", 0)));
        job.run(false);
        assertThat(field("config/flags", "feature_group_khatm")).isEqualTo(false);
        assertThat(field("config/flags", "feature_tracker_sync")).isEqualTo(false);
        assertThat(field("admin/switchesLive", "previous")).isEqualTo(first);
    }

    @Test
    void theEmergencyReachesTheAppWithoutARequest() {
        write("config/flags", Map.of("feature_group_khatm", true, "emergency_online_off", true));
        job.run(false);
        assertThat(defaultOf("emergency_online_off")).isEqualTo("true");
        assertThat(field("admin/switchesLive", "emergencyOff")).isEqualTo(true);
        assertThat(remote.template.path("parameters").has("feature_duas")).isFalse();
        // Publishing switches doesn't end the emergency.
        queue(SwitchTemplateTest.values(Map.of()));
        job.run(false);
        assertThat(defaultOf("emergency_online_off")).isEqualTo("true");
        assertThat(field("config/flags", "emergency_online_off")).isEqualTo(true);
    }

    @Test
    void aBadRequestIsRefusedAndSaysWhy() {
        queue(Map.of("feature_duas", Map.of("android", 500)));
        assertThatThrownBy(() -> job.run(false)).isInstanceOf(JobFailure.class);
        assertThat(field("admin/switches", "state")).isEqualTo("refused");
        assertThat(field("admin/switches", "refusal")).asString().isNotEmpty();
        assertThat(remote.version).isEqualTo(1);
        assertThat(firestore.get("config/flags")).isEmpty();
        job.run(false); // and isn't tried again
    }

    @Test
    void aStopPressedWhilePublishingWins() {
        write("config/flags", Map.of("feature_group_khatm", false, "emergency_online_off", false));
        queue(SwitchTemplateTest.values(Map.of()));
        remote.meanwhile = () -> write("config/flags", Map.of("emergency_online_off", true));
        job.run(false);
        assertThat(field("config/flags", "emergency_online_off")).isEqualTo(true);
        assertThat(defaultOf("emergency_online_off")).isEqualTo("true");
    }

    @Test
    void aWithdrawalWinsOnlyBeforePublishingStarts() {
        queue(SwitchTemplateTest.values(Map.of()));
        remote.meanwhile = () -> write("admin/switches", Map.of("state", "withdrawn"));
        job.run(false);
        assertThat(field("admin/switches", "state")).isEqualTo("withdrawn");
        assertThat(remote.version).isEqualTo(1);
        assertThat(firestore.get("config/flags")).isEmpty();

        // Once it goes to the app, the rules allow no withdrawing any more.
        queue(SwitchTemplateTest.values(Map.of()));
        remote.beforePublishing =
                () -> assertThat(field("admin/switches", "state")).isEqualTo("publishing");
        job.run(false);
        assertThat(field("admin/switches", "state")).isEqualTo("published");
    }

    @Test
    void someoneElsesPublishingIsKept() {
        queue(SwitchTemplateTest.values(Map.of()));
        remote.meanwhile = () -> {
            remote.template.putObject("parameters").putObject("theirs").putObject("defaultValue").put("value", "x");
            remote.version++;
        };
        job.run(false);
        assertThat(defaultOf("theirs")).isEqualTo("x");
        assertThat(field("admin/switches", "state")).isEqualTo("published");
    }

    @Test
    void whenGoogleRefusesTheNextRunFinishes() {
        queue(SwitchTemplateTest.values(Map.of()));
        remote.refuses = true;
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("bad condition");
        assertThat(field("admin/switches", "state")).isEqualTo("publishing");
        assertThat(firestore.get("config/flags")).isEmpty();
        remote.refuses = false;
        job.run(false); // finishes it
        assertThat(field("admin/switches", "state")).isEqualTo("published");
    }
}
