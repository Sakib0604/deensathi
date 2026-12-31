package com.studio71.deensathi.jobs.switches;

import com.studio71.deensathi.jobs.google.ConfigParameters;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

/**
 * Writes switches into a Remote Config template and leaves everything else in
 * it (prayer offsets, dates, conditions made by hand) as it was.
 *
 * <p>Default values stay the app's built-in ones. Each platform gets a
 * condition; a switch at, say, 20% gets one more in front of it, because the
 * first condition that fits decides.
 */
public class SwitchTemplate {
    static final String GROUP_KHATM = "feature_group_khatm";
    static final String TRACKER_SYNC = "feature_tracker_sync";
    static final String REPORT_BUTTON = "feature_report_button";
    static final String EMERGENCY = "emergency_online_off";

    /** Marks conditions this job owns; it removes the ones it no longer needs. */
    private static final String OURS = "switch ";

    private final SwitchCatalog catalog;
    private final Map<String, String> appIds;
    private final ConfigParameters parameters;
    private final JsonMapper json;

    public SwitchTemplate(SwitchCatalog catalog, Map<String, String> appIds, JsonMapper json) {
        this.catalog = catalog;
        this.appIds = appIds;
        this.json = json;
        this.parameters = new ConfigParameters(json);
    }

    /**
     * A changed copy of [live]. [values] are checked percentages, or null to
     * change only the emergency switch.
     */
    public ObjectNode apply(ObjectNode live, Map<String, Map<String, Integer>> values, boolean emergencyOff) {
        var next = live.deepCopy();
        next.remove("version"); // Google's own note about the last publishing
        if (values != null) applySwitches(next, values);
        parameters.setForAll(next, EMERGENCY, Boolean.toString(emergencyOff));
        return next;
    }

    private void applySwitches(ObjectNode template, Map<String, Map<String, Integer>> values) {
        var gradual = new ArrayList<ObjectNode>();
        for (var key : catalog.platforms().keySet()) {
            write(template, key, key, values.get(key), gradual);
        }
        // Members must always be able to report, so the button goes to exactly
        // the same people (same seed).
        write(template, REPORT_BUTTON, GROUP_KHATM, values.get(GROUP_KHATM), gradual);

        var others = new ArrayList<JsonNode>();
        template.path("conditions").forEach(c -> {
            if (!c.path("name").asString("").startsWith(OURS)) others.add(c);
        });
        var conditions = template.putArray("conditions");
        gradual.stream().distinct().forEach(conditions::add);
        appIds.keySet().stream().sorted().forEach(p -> conditions.add(condition(p, isPlatform(p))));
        others.forEach(conditions::add);
    }

    private void write(
            ObjectNode template, String key, String seed, Map<String, Integer> percents, List<ObjectNode> gradual) {
        var parameter = parameters.in(template, key);
        var conditional = parameter.putObject("conditionalValues");
        percents.forEach((platform, percent) -> {
            if (percent > 0 && percent < 100) {
                var name = seed + " " + platform;
                gradual.add(condition(name, isPlatform(platform) + " && percent('" + seed + "') <= " + percent));
                conditional.putObject(OURS + name).put("value", "true");
            }
            conditional.putObject(OURS + platform).put("value", Boolean.toString(percent == 100));
        });
    }

    private String isPlatform(String platform) {
        return "app.id == '" + appIds.get(platform) + "'";
    }

    private ObjectNode condition(String name, String expression) {
        return json.createObjectNode().put("name", OURS + name).put("expression", expression);
    }
}
