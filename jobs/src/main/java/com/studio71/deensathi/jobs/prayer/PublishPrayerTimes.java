package com.studio71.deensathi.jobs.prayer;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.ConfigParameters;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.Firestore.Doc;
import com.studio71.deensathi.jobs.google.Firestore.Write;
import com.studio71.deensathi.jobs.google.RemoteConfig;
import com.studio71.deensathi.jobs.prayer.PrayerDraftCheck.Values;
import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeSet;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

/**
 * Publishes prayer times that one person drafted and another approved in the
 * admin panel: Remote Config, what is live now, and an audit entry.
 *
 * <p>The draft is marked "publishing" first, so nobody can withdraw what the
 * app already has. Safe to run again: the next run finishes what is left.
 */
public class PublishPrayerTimes {
    private static final Logger log = LoggerFactory.getLogger(PublishPrayerTimes.class);
    static final String OFFSETS = "district_offsets";
    static final String RAMADAN = "ramadan_start_bd";
    private static final String DRAFT = "admin/prayerTimes";
    private static final String LIVE = "admin/prayerTimesLive";
    private static final int ATTEMPTS = 3;

    private final Firestore firestore;
    private final RemoteConfig remoteConfig;
    private final PrayerDraftCheck check;
    private final ConfigParameters parameters;
    private final JsonMapper json;
    private final LocalDate today;

    public PublishPrayerTimes(Firestore firestore, RemoteConfig remoteConfig, JsonMapper json, LocalDate today) {
        this.firestore = firestore;
        this.remoteConfig = remoteConfig;
        this.check = new PrayerDraftCheck(json);
        this.parameters = new ConfigParameters(json);
        this.json = json;
        this.today = today;
    }

    public void run(boolean dryRun) {
        for (var i = 0; i < ATTEMPTS; i++) {
            if (attempt(dryRun)) return;
        }
        throw new JobFailure("Things kept changing while publishing; run the job again");
    }

    private boolean attempt(boolean dryRun) {
        var found = firestore.get(DRAFT);
        var state = found.map(d -> d.data().get("state")).orElse("");
        if (!"approved".equals(state) && !"publishing".equals(state)) {
            log.info("No approved prayer times to publish");
            return true;
        }
        var draft = found.orElseThrow();
        var checked = check.check(draft.data(), today);
        if (checked.problem().isPresent()) return refuse(draft, checked.problem().get(), dryRun);

        var values = checked.values();
        var live = firestore.get(LIVE);
        var changes = describe(live.map(d -> d.data().get("values")).orElse(null), values);
        log.info("{}{}", dryRun ? "Would publish: " : "Publishing: ", changes);
        var current = remoteConfig.read();
        var next = apply(current.content(), values);
        if (dryRun) return true;

        if ("approved".equals(state)
                && !firestore.commit(List.of(new Write(DRAFT, Map.of("state", "publishing"), draft.version())))) {
            return false;
        }
        var before = current.content().deepCopy();
        before.remove("version");
        if (!next.equals(before) && !remoteConfig.publish(next, current.etag())) return false;
        finish(draft.data().get("draftId"), live, values, changes);
        log.info("Published");
        return true;
    }

    private boolean refuse(Doc draft, String problem, boolean dryRun) {
        if (!dryRun
                && !firestore.commit(List.of(
                        new Write(DRAFT, Map.of("state", "refused", "refusal", problem), draft.version())))) {
            return false;
        }
        // A failed run, so GitHub tells the owner.
        throw new JobFailure("Refused the prayer times: " + problem);
    }

    ObjectNode apply(ObjectNode live, Values values) {
        var next = live.deepCopy();
        next.remove("version"); // Google's own note about the last publishing
        parameters.setForAll(next, OFFSETS, json.writeValueAsString(values.offsets()));
        parameters.setForAll(next, RAMADAN, values.ramadanStart());
        return next;
    }

    /** The app has the new times now, so this must be written down in any case. */
    private void finish(Object draftId, Optional<Doc> live, Values values, String changes) {
        var now = Instant.now();
        var fields = new LinkedHashMap<String, Object>();
        var published = Map.of("offsets", values.offsets(), "ramadanStart", values.ramadanStart());
        var old = live.map(d -> d.data().get("values")).orElse(null);
        // Publishing the same again mustn't lose the way back.
        if (old != null && !describe(old, values).equals(NO_CHANGES)) fields.put("previous", old);
        fields.put("values", published);
        fields.put("at", now);
        var record = List.of(
                new Write(LIVE, fields, live.map(Doc::version).orElse(null)),
                new Write(
                        "admin/audit/entries/" + UUID.randomUUID(),
                        Map.of(
                                "action", "publishPrayerTimes",
                                "targetId", draftId,
                                "actorUid", "job",
                                "actorRole", "job",
                                "detail", changes,
                                "at", now),
                        null));
        for (var i = 0; i < ATTEMPTS; i++) {
            var writes = new ArrayList<>(record);
            // The owner may have sent a new draft meanwhile; that one stays.
            firestore
                    .get(DRAFT)
                    .filter(d -> draftId.equals(d.data().get("draftId")))
                    .ifPresent(d -> writes.add(new Write(DRAFT, Map.of("state", "published"), d.version())));
            if (firestore.commit(writes)) return;
        }
        throw new JobFailure("The app has the new times, but writing that down failed; run the job again");
    }

    private static final String NO_CHANGES = "no differences";

    /** "1 Ramadan calculated→2027-02-09, 2 districts: bogura, dhaka". */
    private static String describe(Object old, Values values) {
        var before = old instanceof Map<?, ?> m ? m : Map.of();
        var parts = new ArrayList<String>();
        var start = before.get("ramadanStart") instanceof String s ? s : "";
        if (!start.equals(values.ramadanStart())) {
            parts.add("1 Ramadan " + named(start) + "→" + named(values.ramadanStart()));
        }
        var offsets = before.get("offsets") instanceof Map<?, ?> m ? m : Map.of();
        var districts = new TreeSet<String>(values.offsets().keySet());
        offsets.keySet().forEach(k -> districts.add(k.toString()));
        districts.removeIf(d -> plain(offsets.get(d)).equals(plain(values.offsets().get(d))));
        if (!districts.isEmpty()) {
            parts.add(districts.size() + (districts.size() == 1 ? " district: " : " districts: ")
                    + String.join(", ", districts));
        }
        return parts.isEmpty() ? NO_CHANGES : String.join(", ", parts);
    }

    private static String named(String start) {
        return start.isEmpty() ? "calculated" : start;
    }

    /** Firestore gives long numbers, a checked draft has ints. */
    private static Map<String, Long> plain(Object minutes) {
        var map = new LinkedHashMap<String, Long>();
        if (minutes instanceof Map<?, ?> m) {
            m.forEach((k, v) -> {
                if (v instanceof Number n && n.longValue() != 0) map.put(k.toString(), n.longValue());
            });
        }
        return map;
    }
}
