package com.studio71.deensathi.jobs.backup;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.Firestore.Raw;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.zip.GZIPInputStream;
import java.util.zip.GZIPOutputStream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import tools.jackson.databind.json.JsonMapper;

/**
 * Copies the online data into one encrypted file, and puts back what is
 * missing from such a file.
 *
 * <p>Not in it: the synced trackers. They show how somebody practises, and
 * each person's phone has its own copy.
 */
public class Backup {
    private static final Logger log = LoggerFactory.getLogger(Backup.class);

    static final List<String> COLLECTIONS =
            List.of("users", "groups", "inviteCodes", "reports", "config", "admin", "admin/audit/entries", "admin/staff/marks");
    /** Of the 50,000 free reads a day; the app needs the rest. */
    private static final int MAX_READS = 15_000;
    private static final int BATCH = 200;

    private final Firestore firestore;
    private final JsonMapper json;
    private final String projectId;
    private final int maxReads;

    public Backup(Firestore firestore, JsonMapper json, String projectId) {
        this(firestore, json, projectId, MAX_READS);
    }

    Backup(Firestore firestore, JsonMapper json, String projectId, int maxReads) {
        this.firestore = firestore;
        this.json = json;
        this.projectId = projectId;
        this.maxReads = maxReads;
    }

    /** The encrypted file. */
    public byte[] save(String publicKey, Instant now) {
        var key = BackupCipher.publicKey(publicKey); // before spending reads
        var expected = COLLECTIONS.stream().mapToLong(firestore::count).sum();
        if (expected > maxReads) {
            throw new JobFailure("No backup: " + expected + " documents would take too many of the free reads."
                    + " Back up less often, or only what changed");
        }
        var lines = new StringBuilder();
        var count = 0;
        for (var collection : COLLECTIONS) {
            var docs = firestore.all(collection);
            for (var doc : docs) {
                lines.append(json.createObjectNode().put("path", doc.path()).set("fields", doc.fields()))
                        .append('\n');
            }
            log.info("{}: {}", collection, docs.size());
            count += docs.size();
        }
        var head = json.createObjectNode()
                .put("project", projectId)
                .put("at", now.toString())
                .put("documents", count);
        return BackupCipher.lock(zip(head + "\n" + lines), key);
    }

    /** Adds what no longer exists; never changes a document that does. */
    public void restore(byte[] file, String privateKey, boolean dryRun) {
        var lines = unzip(BackupCipher.open(file, BackupCipher.privateKey(privateKey))).lines().toList();
        var head = json.readTree(lines.get(0));
        if (!projectId.equals(head.path("project").asString())) {
            throw new JobFailure("This backup is from another project: " + head.path("project").asString());
        }
        var docs = new ArrayList<Raw>();
        for (var line : lines.subList(1, lines.size())) {
            var doc = json.readTree(line);
            docs.add(new Raw(doc.path("path").asString(), doc.path("fields")));
        }
        if (docs.size() != head.path("documents").asInt()) throw new JobFailure("The backup is incomplete");
        log.info("Backup of {}: {} documents", head.path("at").asString(), docs.size());
        if (dryRun) return;
        var added = 0;
        for (var i = 0; i < docs.size(); i += BATCH) {
            added += firestore.addMissing(docs.subList(i, Math.min(i + BATCH, docs.size())));
        }
        log.info("Put back {}; {} were still there and stay as they are", added, docs.size() - added);
    }

    private static byte[] zip(String text) {
        var bytes = new ByteArrayOutputStream();
        try (var out = new GZIPOutputStream(bytes)) {
            out.write(text.getBytes(StandardCharsets.UTF_8));
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        return bytes.toByteArray();
    }

    private static String unzip(byte[] bytes) {
        try (var in = new GZIPInputStream(new ByteArrayInputStream(bytes))) {
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new JobFailure("The backup is damaged");
        }
    }
}
