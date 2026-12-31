package com.studio71.deensathi.jobs.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.EmulatorFirestore;
import com.studio71.deensathi.jobs.google.FakeMessaging;
import java.time.Instant;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import tools.jackson.databind.json.JsonMapper;

/** The whole job, with the Firestore emulator (firebase/test/run.sh). */
@EnabledIfEnvironmentVariable(named = "FIRESTORE_EMULATOR_HOST", matches = ".+")
class SendPushEmulatorTest {
    private static final String QUEUE = "admin/pushQueue";
    private final JsonMapper json = JsonMapper.builder().build();
    private final EmulatorFirestore db = new EmulatorFirestore(json);
    private final FakeMessaging google = new FakeMessaging(json);
    private Instant now = PushCheckTest.NOW;
    private final SendPush job = new SendPush(db.firestore, google.client(), new PushCheck(json), () -> now);

    @BeforeEach
    void clear() throws Exception {
        db.clear();
    }

    @AfterEach
    void stop() {
        google.close();
    }

    private void queue(Map<String, Object> changes) {
        db.write(QUEUE, PushCheckTest.request(changes));
    }

    @Test
    void sendsEachLanguageItsOwnTextOnce() {
        job.run(false); // nothing queued
        queue(Map.of());
        job.run(true);
        assertThat(google.sent).isEmpty();
        assertThat(db.field(QUEUE, "state")).isEqualTo("queued");

        job.run(false);
        assertThat(google.sent).extracting(m -> m.path("topic").asString()).containsExactly("lang-bn", "lang-en");
        var bangla = google.sent.get(0);
        assertThat(bangla.at("/notification/title").asString()).isEqualTo("শিরোনাম");
        assertThat(bangla.at("/data/route").asString()).isEqualTo("/timetable");
        assertThat(bangla.at("/android/ttl").asString()).isEqualTo("8400s"); // until 7 PM
        assertThat(db.field(QUEUE, "state")).isEqualTo("sent");
        job.run(false);
        assertThat(google.sent).hasSize(2);
    }

    @Test
    void oneLanguageAndNoScreen() {
        queue(Map.of("texts", Map.of("en", PushCheckTest.text("T", "B")), "route", ""));
        job.run(false);
        assertThat(google.sent).hasSize(1);
        assertThat(google.sent.get(0).has("data")).isFalse();
    }

    @Test
    void outsideTheDayItStaysQueued() {
        queue(Map.of());
        // 5:31 PM, 8:30 PM, 3 AM and 8:59 AM in Bangladesh.
        for (var late : new String[] {"20T11:31", "20T14:30", "20T21:00", "21T02:59"}) {
            now = Instant.parse("2027-01-" + late + ":00Z");
            assertThatThrownBy(() -> job.run(false)).hasMessageContaining("stays queued");
        }
        assertThat(google.sent).isEmpty();
        assertThat(db.field(QUEUE, "state")).isEqualTo("queued");
        now = Instant.parse("2027-01-21T03:00:00Z");
        job.run(false);
        assertThat(google.sent).hasSize(2);
    }

    @Test
    void aRunThatStoppedMidwayIsNeverRepeated() {
        queue(Map.of("state", "sending"));
        assertThatThrownBy(() -> job.run(false)).isInstanceOf(JobFailure.class);
        assertThat(google.sent).isEmpty();
        assertThat(db.field(QUEUE, "state")).isEqualTo("failed");
        job.run(false);
        assertThat(google.sent).isEmpty();
    }

    @Test
    void whenGoogleRefusesTheCheckNothingGoesOut() {
        queue(Map.of());
        google.refusesCheck = true;
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("Nothing was sent");
        assertThat(google.sent).isEmpty();
        assertThat(db.field(QUEUE, "state")).isEqualTo("failed");
    }

    @Test
    void aHalfSentMessageSaysWhoGotIt() {
        queue(Map.of());
        google.brokenTopic = "lang-en";
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("Sent to: lang-bn");
        assertThat(db.field(QUEUE, "problem")).asString().contains("lang-bn", "not today");
        assertThat(google.sent).hasSize(1);
        google.brokenTopic = "";
        job.run(false);
        assertThat(google.sent).hasSize(1);
    }

    @Test
    void withdrawnJustInTime() {
        queue(Map.of());
        google.meanwhile = () -> db.write(QUEUE, Map.of("state", "withdrawn"));
        assertThatThrownBy(() -> job.run(false)).hasMessageContaining("nothing was sent");
        assertThat(google.sent).isEmpty();
        assertThat(db.field(QUEUE, "state")).isEqualTo("withdrawn");
    }
}
