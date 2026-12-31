package com.studio71.deensathi.jobs.banner;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.ConfigParameters;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.Firestore.Doc;
import com.studio71.deensathi.jobs.google.Firestore.Write;
import com.studio71.deensathi.jobs.google.RemoteConfig;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import tools.jackson.databind.json.JsonMapper;

/**
 * Publishes the message the owner queued for Home in the admin panel, or
 * takes it away: Remote Config, what is live now, and an audit entry.
 *
 * <p>The request is marked "publishing" first, so nobody can withdraw what
 * the app already has. Safe to run again: the next run finishes what is left.
 */
public class PublishBanner {
    private static final Logger log = LoggerFactory.getLogger(PublishBanner.class);
    static final String BANNER = "announcement_banner";
    private static final String REQUEST = "admin/banner";
    private static final String LIVE = "admin/bannerLive";
    private static final List<Object> WAITING = List.of("queued", "publishing");
    private static final int ATTEMPTS = 3;

    private final Firestore firestore;
    private final RemoteConfig remoteConfig;
    private final ConfigParameters parameters;
    private final JsonMapper json;
    private final LocalDate today;

    public PublishBanner(Firestore firestore, RemoteConfig remoteConfig, JsonMapper json, LocalDate today) {
        this.firestore = firestore;
        this.remoteConfig = remoteConfig;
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
        var found = firestore.get(REQUEST).filter(d -> WAITING.contains(d.data().get("state")));
        if (found.isEmpty()) {
            log.info("No message for Home to publish");
            return true;
        }
        var request = found.get();
        var checked = BannerCheck.check(request.data(), today);
        if (checked.problem().isPresent()) return refuse(request, checked.problem().get(), dryRun);

        var value = checked.value();
        var change = value.isEmpty() ? "no message" : json.writeValueAsString(value);
        log.info("{}{}", dryRun ? "Would publish: " : "Publishing: ", change);
        var current = remoteConfig.read();
        if (dryRun) return true;
        if ("queued".equals(request.data().get("state"))) {
            // Then start over with the marked request.
            return firestore.commit(
                            List.of(new Write(REQUEST, Map.of("state", "publishing"), request.version())))
                    && attempt(false);
        }
        var before = current.content().deepCopy();
        before.remove("version"); // Google's own note about the last publishing
        var next = before.deepCopy();
        parameters.setForAll(next, BANNER, json.writeValueAsString(value));
        if (!next.equals(before) && !remoteConfig.publish(next, current.etag())) return false;
        if (!firestore.commit(record(request, value, change))) return false;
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
        throw new JobFailure("Refused the message for Home: " + problem);
    }

    private List<Write> record(Doc request, Map<String, String> value, String change) {
        var now = Instant.now();
        return List.of(
                new Write(REQUEST, Map.of("state", "published"), request.version()),
                new Write(
                        LIVE,
                        Map.of(
                                "bn", value.getOrDefault("bn", ""),
                                "en", value.getOrDefault("en", ""),
                                "until", value.getOrDefault("until", ""),
                                "at", now),
                        firestore.get(LIVE).map(Doc::version).orElse(null)),
                new Write(
                        "admin/audit/entries/" + UUID.randomUUID(),
                        Map.of(
                                "action", "publishBanner",
                                "targetId", "banner",
                                "actorUid", "job",
                                "actorRole", "job",
                                "detail", change,
                                "at", now),
                        null));
    }
}
