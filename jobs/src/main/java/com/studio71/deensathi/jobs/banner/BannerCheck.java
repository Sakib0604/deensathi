package com.studio71.deensathi.jobs.banner;

import java.time.DateTimeException;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;

/** Checks a requested message for Home again; it comes from a browser. */
final class BannerCheck {
    private static final int MAX_LENGTH = 200;
    private static final int MAX_DAYS = 31;

    private BannerCheck() {}

    /** What the app gets; empty when the message is taken away. */
    record Checked(Map<String, String> value, Optional<String> problem) {}

    static Checked check(Map<String, Object> request, LocalDate today) {
        if (!(request.get("bn") instanceof String bn)
                || !(request.get("en") instanceof String en)
                || !(request.get("until") instanceof String until)) {
            return refused("Something is missing from the request.");
        }
        if (bn.isBlank()) {
            return en.isBlank()
                    ? new Checked(Map.of(), Optional.empty())
                    : refused("The Bangla text is missing.");
        }
        if (bn.length() > MAX_LENGTH || en.length() > MAX_LENGTH) return refused("The text is too long.");
        if (!until.isEmpty()) {
            LocalDate lastDay;
            try {
                lastDay = LocalDate.parse(until);
            } catch (DateTimeException e) {
                return refused("Its last day isn't a date.");
            }
            if (lastDay.isBefore(today)) return refused("Its last day is over. Queue it again if it is still right.");
            if (lastDay.isAfter(today.plusDays(MAX_DAYS))) return refused("Its last day is too far away.");
        }
        var value = new LinkedHashMap<String, String>();
        value.put("bn", bn.strip());
        value.put("en", en.strip());
        value.put("until", until);
        return new Checked(value, Optional.empty());
    }

    private static Checked refused(String problem) {
        return new Checked(null, Optional.of(problem));
    }
}
