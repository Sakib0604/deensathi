package com.studio71.deensathi.jobs.switches;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.Firestore.Doc;
import com.studio71.deensathi.jobs.google.Firestore.Write;
import com.studio71.deensathi.jobs.google.RemoteConfig;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Publishes what the owner queued in the admin panel: Remote Config (what the
 * app shows), {@code config/flags} (what the database rules allow), what is
 * live now, and an audit entry.
 *
 * <p>The request is marked "publishing" before anything reaches the app, so
 * nobody can withdraw what the app already has. Safe to run again at any
 * point: the next run finishes what is left.
 */
public class PublishSwitches {
    private static final Logger log = LoggerFactory.getLogger(PublishSwitches.class);
    private static final String REQUEST = "admin/switches";
    private static final String LIVE = "admin/switchesLive";
    private static final String FLAGS = "config/flags";
    private static final List<Object> WAITING = List.of("queued", "publishing");
    private static final int ATTEMPTS = 3;

    private final Firestore firestore;
    private final RemoteConfig remoteConfig;
    private final SwitchCatalog catalog;
    private final SwitchTemplate template;

    public PublishSwitches(
            Firestore firestore, RemoteConfig remoteConfig, SwitchCatalog catalog, SwitchTemplate template) {
        this.firestore = firestore;
        this.remoteConfig = remoteConfig;
        this.catalog = catalog;
        this.template = template;
    }

    public void run(boolean dryRun) {
        // Somebody may press a button in the panel or console meanwhile; then
        // start over with what is there now.
        for (var i = 0; i < ATTEMPTS; i++) {
            if (attempt(dryRun)) return;
        }
        throw new JobFailure("Things kept changing while publishing; run the job again");
    }

    private boolean attempt(boolean dryRun) {
        var request = firestore.get(REQUEST).filter(d -> WAITING.contains(d.data().get("state")));
        var live = firestore.get(LIVE);
        var flags = firestore.get(FLAGS);
        var emergencyOff = flags.map(d -> d.data().get(SwitchTemplate.EMERGENCY)).orElse(false).equals(true);
        var emergencyKnown = live.map(d -> d.data().get("emergencyOff")).orElse(false).equals(true);
        if (request.isEmpty() && emergencyOff == emergencyKnown) {
            log.info("Nothing to publish");
            return true;
        }

        Map<String, Map<String, Integer>> values = null;
        if (request.isPresent()) {
            var checked = catalog.check(request.get().data().get("values"));
            if (checked.problem().isPresent()) {
                return refuse(request.get(), checked.problem().get(), dryRun);
            }
            values = checked.values();
        }

        var changes = changes(live, values, emergencyKnown, emergencyOff);
        log.info("{}{}", dryRun ? "Would publish: " : "Publishing: ", changes);
        var current = remoteConfig.read();
        var next = template.apply(current.content(), values, emergencyOff);
        var before = current.content().deepCopy();
        before.remove("version");
        if (dryRun) return true;
        if (request.isPresent() && "queued".equals(request.get().data().get("state"))) {
            // Then start over with the marked request.
            return firestore.commit(
                            List.of(new Write(REQUEST, Map.of("state", "publishing"), request.get().version())))
                    && attempt(false);
        }
        if (!next.equals(before) && !remoteConfig.publish(next, current.etag())) return false;
        if (!firestore.commit(writes(request, live, flags, values, emergencyOff, changes))) return false;
        log.info("Published");
        return true;
    }

    private boolean refuse(Doc request, String problem, boolean dryRun) {
        if (!dryRun
                && !firestore.commit(List.of(new Write(
                        REQUEST, Map.of("state", "refused", "refusal", problem), request.version())))) {
            return false;
        }
        // A failed run, so GitHub tells the owner.
        throw new JobFailure("Refused the request: " + problem);
    }

    private List<Write> writes(
            Optional<Doc> request,
            Optional<Doc> live,
            Optional<Doc> flags,
            Map<String, Map<String, Integer>> values,
            boolean emergencyOff,
            String changes) {
        var now = Instant.now();
        var writes = new ArrayList<Write>();
        var nowLive = new LinkedHashMap<String, Object>();
        nowLive.put("emergencyOff", emergencyOff);
        if (values != null) {
            var old = live.map(d -> d.data().get("values")).orElse(null);
            // Publishing the same again mustn't lose the way back.
            if (old != null && !describe(old, values).isEmpty()) nowLive.put("previous", old);
            nowLive.put("values", values);
            nowLive.put("at", now);
            writes.add(new Write(REQUEST, Map.of("state", "published"), request.orElseThrow().version()));
            // The rules can't know who is among the 20%, so they allow
            // everyone as soon as anyone has it.
            writes.add(new Write(
                    FLAGS,
                    Map.of(
                            SwitchTemplate.GROUP_KHATM, anyoneHas(SwitchTemplate.GROUP_KHATM, values),
                            SwitchTemplate.TRACKER_SYNC, anyoneHas(SwitchTemplate.TRACKER_SYNC, values),
                            SwitchTemplate.EMERGENCY, emergencyOff),
                    flags.map(Doc::version).orElse(null)));
        }
        writes.add(new Write(LIVE, nowLive, live.map(Doc::version).orElse(null)));
        writes.add(new Write(
                "admin/audit/entries/" + UUID.randomUUID(),
                Map.of(
                        "action", "publishSwitches",
                        "targetId", "switches",
                        "actorUid", "job",
                        "actorRole", "job",
                        "detail", changes,
                        "at", now),
                null));
        return writes;
    }

    private static boolean anyoneHas(String key, Map<String, Map<String, Integer>> values) {
        return values.get(key).values().stream().anyMatch(n -> n > 0);
    }

    private String changes(
            Optional<Doc> live, Map<String, Map<String, Integer>> values, boolean wasOff, boolean isOff) {
        var parts = new ArrayList<String>();
        if (values != null) parts.addAll(describe(live.map(d -> d.data().get("values")).orElse(null), values));
        if (wasOff != isOff) parts.add(isOff ? "everything online off" : "online features allowed");
        return parts.isEmpty() ? "no differences" : String.join(", ", parts);
    }

    /** "feature_duas android 100→0"; without an old value, only the new one. */
    private static List<String> describe(Object old, Map<String, Map<String, Integer>> values) {
        var parts = new ArrayList<String>();
        values.forEach((key, percents) -> percents.forEach((platform, percent) -> {
            var before = old instanceof Map<?, ?> m && m.get(key) instanceof Map<?, ?> p ? p.get(platform) : null;
            if (before == null) {
                parts.add(key + " " + platform + " " + percent);
            } else if (!Objects.equals(before, percent.longValue())) {
                parts.add(key + " " + platform + " " + before + "→" + percent);
            }
        }));
        return parts;
    }
}
