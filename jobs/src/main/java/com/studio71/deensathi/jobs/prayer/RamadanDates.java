package com.studio71.deensathi.jobs.prayer;

import java.time.LocalDate;
import java.time.temporal.JulianFields;

/** The app's tabular calendar (hijri_date.dart), only as far as 1 Ramadan. */
final class RamadanDates {
    private static final int EPOCH = 1948440;
    private static final int DAYS = 30;

    /** How far an announced start may be from the calculated one. */
    private static final int MAX_SHIFT = 1;

    private RamadanDates() {}

    static LocalDate start(int hijriYear) {
        var day = 1
                + (long) Math.ceil(29.5 * 8)
                + (hijriYear - 1) * 354L
                + Math.floorDiv(3 + 11 * hijriYear, 30)
                + EPOCH
                - 1;
        return LocalDate.EPOCH.with(JulianFields.JULIAN_DAY, day);
    }

    /** This Ramadan, or the next one once it is over. */
    static LocalDate currentOrNext(LocalDate today) {
        var year = (int) Math.floorDiv(30 * (today.getLong(JulianFields.JULIAN_DAY) - EPOCH) + 10646, 10631L);
        var start = start(year);
        return today.isAfter(start.plusDays(DAYS - 1)) ? start(year + 1) : start;
    }

    static boolean isPossibleStart(LocalDate announced, LocalDate today) {
        var calculated = currentOrNext(today);
        return !announced.isBefore(calculated.minusDays(MAX_SHIFT))
                && !announced.isAfter(calculated.plusDays(MAX_SHIFT));
    }
}
