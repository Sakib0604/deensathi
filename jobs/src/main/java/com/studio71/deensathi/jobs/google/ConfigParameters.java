package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.io.IOException;
import java.io.UncheckedIOException;
import org.springframework.core.io.ClassPathResource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

/** Finds or adds one parameter in a Remote Config template. */
public class ConfigParameters {
    private final JsonNode builtIn;

    public ConfigParameters(JsonMapper json) {
        try (var in = new ClassPathResource("remoteconfig.template.json").getInputStream()) {
            this.builtIn = json.readTree(in).path("parameters");
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** The parameter itself, to change; a missing one is added as the app ships it. */
    public ObjectNode in(ObjectNode template, String key) {
        for (var group : template.path("parameterGroups")) {
            if (group.path("parameters").has(key)) {
                throw new JobFailure(key + " was moved into a group in the Firebase console; move it out first");
            }
        }
        var parameters = template.path("parameters") instanceof ObjectNode p ? p : template.putObject("parameters");
        if (!(parameters.path(key) instanceof ObjectNode)) {
            parameters.set(key, builtIn.path(key).deepCopy());
        }
        return (ObjectNode) parameters.path(key);
    }

    /** The same value for everyone. */
    public void setForAll(ObjectNode template, String key, String value) {
        var parameter = in(template, key);
        parameter.remove("conditionalValues");
        parameter.putObject("defaultValue").put("value", value);
    }
}
