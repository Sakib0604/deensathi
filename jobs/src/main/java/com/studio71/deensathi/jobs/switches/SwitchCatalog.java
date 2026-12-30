package com.studio71.deensathi.jobs.switches;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;
import org.springframework.core.io.ClassPathResource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/** Which switches exist and on which platforms ({@code firebase/switches.json}). */
public record SwitchCatalog(Map<String, List<String>> platforms) {

    public static SwitchCatalog load(JsonMapper json) {
        try (var in = new ClassPathResource("switches.json").getInputStream()) {
            return new SwitchCatalog(json.readValue(in, new TypeReference<LinkedHashMap<String, List<String>>>() {}));
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** Percentages by switch and platform; either complete and in range, or refused. */
    public record Checked(Map<String, Map<String, Integer>> values, Optional<String> problem) {}

    /**
     * The request comes from a browser, so nothing in it is trusted. Problems
     * name only switches from the catalog, never the text that was sent.
     */
    public Checked check(Object raw) {
        if (!(raw instanceof Map<?, ?> request)) return refused("The request has no values.");
        if (!platforms.keySet().containsAll(request.keySet())) {
            return refused("The request has a switch this job doesn't know.");
        }
        var values = new LinkedHashMap<String, Map<String, Integer>>();
        for (var entry : platforms.entrySet()) {
            var key = entry.getKey();
            if (!(request.get(key) instanceof Map<?, ?> given) || given.size() != entry.getValue().size()) {
                return refused(key + " doesn't name exactly its platforms.");
            }
            var percents = new TreeMap<String, Integer>();
            for (var platform : entry.getValue()) {
                if (!(given.get(platform) instanceof Long n) || n < 0 || n > 100) {
                    return refused(key + " needs 0 to 100 for " + platform + ".");
                }
                percents.put(platform, n.intValue());
            }
            values.put(key, percents);
        }
        return new Checked(values, Optional.empty());
    }

    private static Checked refused(String problem) {
        return new Checked(Map.of(), Optional.of(problem));
    }
}
