package com.studio71.deensathi.jobs.backup;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.backup.BackupCipherTest.Pems;
import com.studio71.deensathi.jobs.google.EmulatorFirestore;
import com.studio71.deensathi.jobs.google.Firestore.Raw;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import tools.jackson.databind.json.JsonMapper;

/** Backup and restore with the Firestore emulator (firebase/test/run.sh). */
@EnabledIfEnvironmentVariable(named = "FIRESTORE_EMULATOR_HOST", matches = ".+")
class BackupEmulatorTest {
    private static final Pems KEYS = Pems.generate(3072);

    private final JsonMapper json = JsonMapper.builder().build();
    private final EmulatorFirestore db = new EmulatorFirestore(json);
    private final Backup backup = new Backup(db.firestore, json, "p");

    @BeforeEach
    void clear() throws Exception {
        db.clear();
    }

    private List<Raw> everything() {
        var docs = new ArrayList<Raw>();
        Backup.COLLECTIONS.forEach(c -> docs.addAll(db.firestore.all(c)));
        return docs;
    }

    @Test
    void whatWasLostComesBackExactly() throws Exception {
        // Every kind of value, whatever the app will store one day.
        db.firestore.addMissing(List.of(new Raw("config/kinds", json.readTree("""
                {"s": {"stringValue": "দ্বীন"}, "i": {"integerValue": "7"}, "d": {"doubleValue": 0.5},
                 "n": {"nullValue": null}, "b": {"booleanValue": true},
                 "t": {"timestampValue": "2027-01-20T10:00:00.123456Z"},
                 "a": {"arrayValue": {"values": [{"stringValue": "x"}]}},
                 "m": {"mapValue": {"fields": {"1": {"stringValue": "y"}}}}}"""))));
        for (var i = 0; i < 301; i++) db.write("users/u" + i, Map.of("displayName", "name " + i)); // two pages
        db.write("users/u1/tracker/2027-02", Map.of("ticks", Map.of("09_fast", true)));
        db.write("groups/g", Map.of("name", "পরিবার", "members", Map.of("u1", Map.of("joinedAt", Instant.now()))));
        db.write("admin/audit/entries/e", Map.of("action", "blockUser"));
        var before = everything();
        assertThat(before).hasSize(304);

        var file = backup.save(KEYS.open(), Instant.now());
        assertThat(new String(file, StandardCharsets.ISO_8859_1)).doesNotContain("displayName");
        clear();
        backup.restore(file, KEYS.secret(), true);
        assertThat(everything()).isEmpty();
        backup.restore(file, KEYS.secret(), false);
        assertThat(everything()).isEqualTo(before);
        assertThat(db.firestore.get("users/u1/tracker/2027-02")).isEmpty(); // never in a backup

        // What people did since then stays.
        db.write("groups/g", Map.of("name", "নতুন নাম"));
        backup.restore(file, KEYS.secret(), false);
        assertThat(db.field("groups/g", "name")).isEqualTo("নতুন নাম");
    }

    @Test
    void refusesAnotherProjectAndTooManyReads() {
        db.write("users/a", Map.of("displayName", "a"));
        db.write("users/b", Map.of("displayName", "b"));
        var file = backup.save(KEYS.open(), Instant.now());
        assertThatThrownBy(() -> new Backup(db.firestore, json, "q").restore(file, KEYS.secret(), false))
                .hasMessageContaining("another project");
        assertThatThrownBy(() -> new Backup(db.firestore, json, "p", 1).save(KEYS.open(), Instant.now()))
                .hasMessageContaining("2 documents");
    }
}
