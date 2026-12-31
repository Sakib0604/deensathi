package com.studio71.deensathi.jobs.usage;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.Monitoring;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Compares Firestore's use with the free daily limits. Beyond them online
 * features stop until the next reset; nothing is ever billed.
 *
 * <p>Too close to a limit is a failed run, so GitHub emails the owner.
 */
public class CheckUsage {
    private static final Logger log = LoggerFactory.getLogger(CheckUsage.class);
    private static final ZoneId RESETS_IN = ZoneId.of("America/Los_Angeles");
    /** Early, because Google counts some reads that these numbers leave out. */
    private static final int ALERT_PERCENT = 60;

    private static final Map<String, Integer> LIMITS = new LinkedHashMap<>();

    static {
        LIMITS.put("read", 50_000);
        LIMITS.put("write", 20_000);
        LIMITS.put("delete", 20_000);
    }

    private final Monitoring monitoring;
    private final Instant now;

    public CheckUsage(Monitoring monitoring, Instant now) {
        this.monitoring = monitoring;
        this.now = now;
    }

    record Day(Instant from, Instant to) {}

    /**
     * The free day so far. In its first hour the day before, complete: the
     * job runs just before the reset in winter and just after it in summer.
     */
    static Day dayToCheck(Instant now) {
        var start = now.minus(Duration.ofHours(1)).atZone(RESETS_IN).truncatedTo(ChronoUnit.DAYS);
        var end = start.plusDays(1).toInstant();
        return new Day(start.toInstant(), end.isBefore(now) ? end : now);
    }

    public void run() {
        var day = dayToCheck(now);
        List<String> close = new ArrayList<>();
        LIMITS.forEach((what, limit) -> {
            var used = monitoring.sum(
                    "firestore.googleapis.com/document/" + what + "_ops_count", day.from(), day.to());
            var line = "%s: %,d of %,d (%d%%)".formatted(what + "s", used, limit, used * 100 / limit);
            log.info(line);
            if (used * 100 >= (long) limit * ALERT_PERCENT) close.add(line);
        });
        if (!close.isEmpty()) {
            throw new JobFailure("Close to Firestore's free daily limit: " + String.join(", ", close));
        }
    }
}
