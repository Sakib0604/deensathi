package com.studio71.deensathi.jobs.switches;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.JobFailure;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

class SwitchTemplateTest {
    static final JsonMapper json = JsonMapper.builder().build();
    static final SwitchCatalog catalog = SwitchCatalog.load(json);
    static final Map<String, String> APPS = Map.of("android", "A1", "web", "W1");

    private final SwitchTemplate template = new SwitchTemplate(catalog, APPS, json);

    /** Everything on, except what [changes] says ("key platform" to percent). */
    static Map<String, Map<String, Integer>> values(Map<String, Integer> changes) {
        var values = new LinkedHashMap<String, Map<String, Integer>>();
        catalog.platforms().forEach((key, platforms) -> {
            var percents = new TreeMap<String, Integer>();
            for (var p : platforms) percents.put(p, changes.getOrDefault(key + " " + p, 100));
            values.put(key, percents);
        });
        return values;
    }

    /** What an app gets: the first of its conditions in the list decides. */
    private static String resolve(ObjectNode t, String key, String appId, int bucket) {
        var parameter = t.path("parameters").path(key);
        for (var c : t.path("conditions")) {
            var expression = c.path("expression").asString();
            var fits = expression.startsWith("app.id == '" + appId + "'")
                    && (!expression.contains("<=") || bucket <= Integer.parseInt(expression.split("<= ")[1]));
            var value = parameter.path("conditionalValues").path(c.path("name").asString());
            if (fits && !value.isMissingNode()) return value.path("value").asString();
        }
        return parameter.path("defaultValue").path("value").asString();
    }

    @Test
    void eachPlatformGetsItsOwnValue() {
        var t = template.apply(json.createObjectNode(), values(Map.of("feature_duas web", 0)), false);
        assertThat(resolve(t, "feature_duas", "A1", 1)).isEqualTo("true");
        assertThat(resolve(t, "feature_duas", "W1", 1)).isEqualTo("false");
        // An app of another platform (iOS later) keeps the built-in value.
        assertThat(resolve(t, "feature_duas", "other", 1)).isEqualTo("true");
        assertThat(resolve(t, "feature_group_khatm", "other", 1)).isEqualTo("false");
    }

    @Test
    void aShareOfThePeopleGetsGroupKhatmAndAlwaysTheReportButtonWithIt() {
        var t = template.apply(
                json.createObjectNode(),
                values(Map.of("feature_group_khatm android", 20, "feature_group_khatm web", 0)),
                false);
        for (var key : List.of("feature_group_khatm", "feature_report_button")) {
            assertThat(resolve(t, key, "A1", 20)).isEqualTo("true");
            assertThat(resolve(t, key, "A1", 21)).isEqualTo("false");
            assertThat(resolve(t, key, "W1", 1)).isEqualTo("false");
        }
        assertThat(t.path("conditions").path(0).path("expression").asString())
                .isEqualTo("app.id == 'A1' && percent('feature_group_khatm') <= 20");
        assertThat(t.path("conditions")).hasSize(3);
    }

    @Test
    void everythingElseStaysAndOldConditionsGo() {
        var live = (ObjectNode) json.readTree("""
                {"conditions": [
                   {"name": "switch old", "expression": "true"},
                   {"name": "mine", "expression": "device.os == 'ios'"}],
                 "parameters": {
                   "district_offsets": {"defaultValue": {"value": "{\\"dhaka\\":{\\"fajr\\":1}}"}},
                   "hijri_offset_bd": {"defaultValue": {"value": "0"},
                     "conditionalValues": {"mine": {"value": "1"}}}},
                 "version": {"versionNumber": "7"}}""");
        var before = live.deepCopy();
        var t = template.apply(live, values(Map.of()), false);
        assertThat(live).isEqualTo(before);
        for (var key : List.of("district_offsets", "hijri_offset_bd")) {
            assertThat(t.path("parameters").path(key)).isEqualTo(before.path("parameters").path(key));
        }
        assertThat(t.path("conditions")).extracting(c -> c.path("name").asString())
                .containsExactly("switch android", "switch web", "mine");
        assertThat(t.has("version")).isFalse();
        // Doing it again changes nothing.
        assertThat(template.apply(t, values(Map.of()), false)).isEqualTo(t);
    }

    @Test
    void theEmergencyAloneTouchesOnlyItself() {
        var live = template.apply(json.createObjectNode(), values(Map.of()), false);
        var t = template.apply(live, null, true);
        assertThat(resolve(t, "emergency_online_off", "A1", 1)).isEqualTo("true");
        ((ObjectNode) t.path("parameters")).set("emergency_online_off",
                live.path("parameters").path("emergency_online_off"));
        assertThat(t).isEqualTo(live);
    }

    @Test
    void aSwitchMovedIntoAGroupIsAskedAbout() {
        var live = (ObjectNode) json.readTree(
                "{\"parameterGroups\": {\"g\": {\"parameters\": {\"feature_duas\": {}}}}}");
        assertThatThrownBy(() -> template.apply(live, values(Map.of()), false))
                .isInstanceOf(JobFailure.class)
                .hasMessageContaining("feature_duas");
    }

    @Test
    void requestsAreCompleteAndInRangeOrRefused() {
        var good = new LinkedHashMap<String, Object>();
        catalog.platforms().forEach((key, platforms) -> {
            var on = new LinkedHashMap<String, Object>();
            platforms.forEach(p -> on.put(p, 100L));
            good.put(key, on);
        });
        assertThat(catalog.check(good).values()).isEqualTo(values(Map.of()));

        for (var bad : List.<Map<String, Object>>of(
                Map.of("district_offsets", Map.of("android", 1L)),
                Map.of("feature_duas", Map.of("android", 100L)),
                Map.of("feature_duas", Map.of("android", 101L, "web", 0L)),
                Map.of("feature_duas", Map.of("android", -1L, "web", 0L)),
                Map.of("feature_duas", Map.of("android", "100", "web", 0L)),
                Map.of("feature_duas", Map.of("android", 1L, "web", 0L, "ios", 0L)),
                Map.of("feature_duas", "on"))) {
            var request = new LinkedHashMap<>(good);
            request.putAll(bad);
            assertThat(catalog.check(request).problem()).as("%s", bad).isPresent();
        }
        good.remove("feature_duas");
        assertThat(catalog.check(good).problem()).isPresent();
        assertThat(catalog.check(null).problem()).isPresent();
    }
}
