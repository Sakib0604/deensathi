package com.studio71.deensathi.jobs.prayer;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.HashSet;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.TreeMap;
import org.springframework.core.io.ClassPathResource;
import tools.jackson.databind.json.JsonMapper;

/**
 * Checks an approved draft again before it can change anybody's prayer times.
 * It comes from a browser, so nothing in it is trusted, and problems never
 * repeat the text that was sent.
 */
public class PrayerDraftCheck {
    private static final Set<String> PRAYERS = Set.of("fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha");
    private static final int MAX_MINUTES = 5;

    private final Set<String> districts = new HashSet<>();

    public PrayerDraftCheck(JsonMapper json) {
        try (var in = new ClassPathResource("districts.json").getInputStream()) {
            json.readTree(in).path("districts").forEach(d -> districts.add(d.path("id").asString()));
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** Offsets by district and prayer; [ramadanStart] is "" for "calculated". */
    public record Values(Map<String, Map<String, Integer>> offsets, String ramadanStart) {}

    public record Checked(Values values, Optional<String> problem) {}

    public Checked check(Map<String, Object> draft, LocalDate today) {
        if (!(draft.get("byUid") instanceof String author)
                || !(draft.get("reviewedBy") instanceof String reviewer)
                || author.isBlank()
                || reviewer.isBlank()
                || author.equals(reviewer)) {
            return refused("Two different people have to agree on prayer times.");
        }
        if (!(draft.get("values") instanceof Map<?, ?> values)
                || !(values.get("offsets") instanceof Map<?, ?> given)
                || !(values.get("ramadanStart") instanceof String start)) {
            return refused("The draft has no values.");
        }
        if (!start.isEmpty()) {
            try {
                if (!RamadanDates.isPossibleStart(LocalDate.parse(start), today)) {
                    return refused("1 Ramadan is more than a day from the calculated date.");
                }
            } catch (DateTimeParseException e) {
                return refused("1 Ramadan isn't a date.");
            }
        }
        var offsets = new TreeMap<String, Map<String, Integer>>();
        for (var entry : given.entrySet()) {
            if (!(entry.getKey() instanceof String district) || !districts.contains(district)) {
                return refused("The draft has a district this job doesn't know.");
            }
            if (!(entry.getValue() instanceof Map<?, ?> minutes)) {
                return refused(district + " has no offsets.");
            }
            var clean = new TreeMap<String, Integer>();
            for (var m : minutes.entrySet()) {
                if (!(m.getKey() instanceof String prayer) || !PRAYERS.contains(prayer)) {
                    return refused(district + " has a prayer this job doesn't know.");
                }
                if (!(m.getValue() instanceof Long n) || n < -MAX_MINUTES || n > MAX_MINUTES) {
                    return refused(district + " needs -5 to 5 minutes for " + prayer + ".");
                }
                if (n != 0) clean.put(prayer, n.intValue());
            }
            if (!clean.isEmpty()) offsets.put(district, clean);
        }
        return new Checked(new Values(offsets, start), Optional.empty());
    }

    private static Checked refused(String problem) {
        return new Checked(null, Optional.of(problem));
    }
}
