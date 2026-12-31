package com.studio71.deensathi.jobs.push;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import org.springframework.core.io.ClassPathResource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/** Checks a queued message again; it comes from a browser. */
public class PushCheck {
    private static final List<String> LANGUAGES = List.of("bn", "en");
    private static final int MAX_TITLE = 100;
    private static final int MAX_BODY = 400;

    /** Older ones have probably lost their point ("tomorrow ..."). */
    private static final Duration MAX_AGE = Duration.ofDays(2);

    private final Set<String> screens;

    public PushCheck(JsonMapper json) {
        try (var in = new ClassPathResource("push_screens.json").getInputStream()) {
            this.screens = json.readValue(in, new TypeReference<Set<String>>() {});
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    public record Text(String title, String body) {}

    /** Texts by language; [route] is "" when a tap just opens the app. */
    public record Message(Map<String, Text> texts, String route) {}

    public record Checked(Message message, Optional<String> problem) {}

    public Checked check(Map<String, Object> request, Instant now) {
        if (!(request.get("at") instanceof Instant at) || at.isBefore(now.minus(MAX_AGE))) {
            return refused("It waited for more than two days. Queue it again if it is still right.");
        }
        if (!(request.get("route") instanceof String route) || !(route.isEmpty() || screens.contains(route))) {
            return refused("A tap would open a screen this job doesn't know.");
        }
        if (!(request.get("texts") instanceof Map<?, ?> given)
                || given.isEmpty()
                || !LANGUAGES.containsAll(given.keySet())) {
            return refused("The message has no text in a language the app has.");
        }
        var texts = new LinkedHashMap<String, Text>();
        for (var language : LANGUAGES) {
            if (!given.containsKey(language)) continue;
            if (!(given.get(language) instanceof Map<?, ?> t)
                    || !(t.get("title") instanceof String title)
                    || !(t.get("body") instanceof String body)
                    || !fits(title, MAX_TITLE)
                    || !fits(body, MAX_BODY)) {
                return refused("The text for " + language + " is empty or too long.");
            }
            texts.put(language, new Text(title, body));
        }
        return new Checked(new Message(texts, route), Optional.empty());
    }

    private static boolean fits(String text, int max) {
        return !text.isBlank() && text.length() <= max;
    }

    private static Checked refused(String problem) {
        return new Checked(null, Optional.of(problem));
    }
}
