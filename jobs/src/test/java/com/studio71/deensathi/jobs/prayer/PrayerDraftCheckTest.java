package com.studio71.deensathi.jobs.prayer;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class PrayerDraftCheckTest {
    static final LocalDate TODAY = LocalDate.of(2026, 12, 30);
    private final PrayerDraftCheck check = new PrayerDraftCheck(JsonMapper.builder().build());

    static Map<String, Object> draft(Object offsets, Object ramadanStart) {
        return Map.of(
                "values", Map.of("offsets", offsets, "ramadanStart", ramadanStart),
                "byUid", "boss",
                "reviewedBy", "rev");
    }

    @Test
    void theCalendarIsTheApps() {
        // From HijriDate(year, 9, 1).toGregorian() in the app.
        assertThat(List.of(1447, 1448, 1449, 1450, 1451, 1452))
                .extracting(RamadanDates::start)
                .extracting(LocalDate::toString)
                .containsExactly("2026-02-18", "2027-02-08", "2028-01-28", "2029-01-16", "2030-01-06", "2030-12-26");
        assertThat(RamadanDates.currentOrNext(TODAY)).isEqualTo("2027-02-08");
        assertThat(RamadanDates.currentOrNext(LocalDate.of(2027, 3, 9))).isEqualTo("2027-02-08");
        assertThat(RamadanDates.currentOrNext(LocalDate.of(2027, 3, 10))).isEqualTo("2028-01-28");
    }

    @Test
    void goodValuesPassAndZerosAreDropped() {
        var ok = check.check(
                draft(Map.of("dhaka", Map.of("fajr", -5L, "isha", 0L), "coxs-bazar", Map.of("asr", 0L)), "2027-02-09"),
                TODAY);
        assertThat(ok.problem()).isEmpty();
        assertThat(ok.values().offsets()).isEqualTo(Map.of("dhaka", Map.of("fajr", -5)));
        for (var start : List.of("", "2027-02-07", "2027-02-08")) {
            assertThat(check.check(draft(Map.of(), start), TODAY).problem()).isEmpty();
        }
    }

    @Test
    void anythingElseIsRefused() {
        for (var bad : List.<Map<String, Object>>of(
                draft(Map.of("dhaka", Map.of("fajr", 6L)), ""),
                draft(Map.of("dhaka", Map.of("fajr", Long.MIN_VALUE)), ""),
                draft(Map.of("dhaka", Map.of("fajr", 1.5)), ""),
                draft(Map.of("dhaka", Map.of("lunch", 1L)), ""),
                draft(Map.of("dhaka", 1L), ""),
                draft(Map.of("london", Map.of("fajr", 1L)), ""),
                draft("x", ""),
                draft(Map.of(), 1L),
                draft(Map.of(), "2027-02-06"),
                draft(Map.of(), "2027-02-10"),
                draft(Map.of(), "soon"),
                Map.of("byUid", "boss", "reviewedBy", "rev"))) {
            assertThat(check.check(bad, TODAY).problem()).as("%s", bad).isPresent();
        }
    }

    @Test
    void onePersonIsNotEnough() {
        for (var reviewer : new String[] {"boss", "", null}) {
            var draft = new HashMap<>(draft(Map.of(), ""));
            draft.put("reviewedBy", reviewer);
            assertThat(check.check(draft, TODAY).problem()).isPresent();
        }
    }
}
