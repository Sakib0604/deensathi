package com.studio71.deensathi.jobs.push;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class PushCheckTest {
    /** 4:40 PM in Bangladesh. */
    static final Instant NOW = Instant.parse("2027-01-20T10:40:00Z");

    private final PushCheck check = new PushCheck(JsonMapper.builder().build());

    static Map<String, Object> request(Map<String, Object> changes) {
        var request = new HashMap<String, Object>(Map.of(
                "texts", Map.of("bn", text("শিরোনাম", "লেখা"), "en", text("Title", "Body")),
                "route", "/timetable",
                "state", "queued",
                "byUid", "boss",
                "at", NOW.minus(Duration.ofHours(1))));
        request.putAll(changes);
        return request;
    }

    static Map<String, Object> text(Object title, Object body) {
        return Map.of("title", title, "body", body);
    }

    @Test
    void goodMessagesPass() {
        var both = check.check(request(Map.of()), NOW);
        assertThat(both.problem()).isEmpty();
        assertThat(both.message().texts()).containsOnlyKeys("bn", "en");
        for (var good : List.<Map<String, Object>>of(
                Map.of("route", ""),
                Map.of("texts", Map.of("en", text("x".repeat(100), "x".repeat(400)))),
                Map.of("at", NOW.minus(Duration.ofHours(47))))) {
            assertThat(check.check(request(good), NOW).problem()).as("%s", good).isEmpty();
        }
    }

    @Test
    void anythingElseIsRefused() {
        for (var bad : List.<Map<String, Object>>of(
                Map.of("at", NOW.minus(Duration.ofHours(49))),
                Map.of("at", "today"),
                Map.of("route", "https://example.com"),
                Map.of("route", "/groups/x"),
                Map.of("texts", "x"),
                Map.of("texts", Map.of()),
                Map.of("texts", Map.of("fr", text("T", "B"))),
                Map.of("texts", Map.of("en", text(" ", "B"))),
                Map.of("texts", Map.of("en", text("T", 1L))),
                Map.of("texts", Map.of("en", text("x".repeat(101), "B"))),
                Map.of("texts", Map.of("en", text("T", "x".repeat(401)))),
                Map.of("texts", Map.of("bn", "x", "en", text("T", "B"))))) {
            assertThat(check.check(request(bad), NOW).problem()).as("%s", bad).isPresent();
        }
    }
}
