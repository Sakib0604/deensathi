package com.studio71.deensathi.jobs.switches;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.Firestore.Doc;
import com.studio71.deensathi.jobs.google.Firestore.Write;
import com.studio71.deensathi.jobs.google.GoogleHttp;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;

/** The whole job, with the Firestore emulator (firebase/test/run.sh). */
@EnabledIfEnvironmentVariable(named = "FIRESTORE_EMULATOR_HOST", matches = ".+")
class PublishSwitchesEmulatorTest {
    private static final String PROJECT = "demo-deensathi";
    private final String host = System.getenv("FIRESTORE_EMULATOR_HOST");
    private final Firestore firestore =
            Firestore.emulator(new GoogleHttp(SwitchTemplateTest.json), host, PROJECT);
    private final FakeRemoteConfig remote = new FakeRemoteConfig(SwitchTemplateTest.json);
    private final PublishSwitches job = new PublishSwitches(
            firestore,
            remote.client(),
            SwitchTemplateTest.catalog,
            new SwitchTemplate(SwitchTemplateTest.catalog, SwitchTemplateTest.APPS, SwitchTemplateTest.json));

    @BeforeEach
    void clear() throws Exception {
        var url = "http://" + host + "/emulator/v1/projects/" + PROJECT + "/databases/(default)/documents";
        HttpClient.newHttpClient()
                .send(HttpRequest.newBuilder(URI.create(url)).DELETE().build(), HttpResponse.BodyHandlers.discarding());
    }

    @AfterEach
    void stop() {
        remote.close();
    }

    private void write(String path, Map<String, Object> fields) {
        var version = firestore.get(path).map(Doc::version).orElse(null);
        assertThat(firestore.commit(List.of(new Write(path, fields, version)))).isTrue();
    }

    private void queue(Object values) {
        write("admin/switches", Map.of("values", values, "state", "queued", "byUid", "boss", "at", Instant.now()));
    }

    private Object field(String path, String name) {
        return firestore.get(path).orElseThrow().data().get(name);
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
                .isEqualTo(Map.of("feature_group_khatm", true, "emergency_online_off", false));
        assertThat(field("admin/switchesLive", "previous")).isNull();

        job.run(false);
        assertThat(remote.version).isEqualTo(2);

        var first = field("admin/switchesLive", "values");
        queue(SwitchTemplateTest.values(Map.of("feature_group_khatm android", 0, "feature_group_khatm web", 0)));
        job.run(false);
        assertThat(field("config/flags", "feature_group_khatm")).isEqualTo(false);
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
    void aRequestWithdrawnWhilePublishingIsTakenBack() {
        queue(SwitchTemplateTest.values(Map.of()));
        remote.meanwhile = () -> write("admin/switches", Map.of("state", "withdrawn"));
        job.run(false);
        assertThat(field("admin/switches", "state")).isEqualTo("withdrawn");
        assertThat(firestore.get("config/flags")).isEmpty();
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
    void whenGoogleRefusesNothingIsWritten() {
        queue(SwitchTemplateTest.values(Map.of()));
        remote.refuses = true;
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("bad condition");
        assertThat(field("admin/switches", "state")).isEqualTo("queued");
        assertThat(firestore.get("config/flags")).isEmpty();
    }
}
