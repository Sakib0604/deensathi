package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.node.JsonNodeFactory;
import tools.jackson.databind.node.ObjectNode;

/** Firestore over REST: read a document, and write several or none. */
public class Firestore {
    private static final JsonNodeFactory nodes = JsonNodeFactory.instance;

    private final GoogleHttp http;
    private final String base;
    private final String root;
    private final Map<String, String> headers;

    private Firestore(GoogleHttp http, String origin, String projectId, String token) {
        this.http = http;
        this.root = "projects/" + projectId + "/databases/(default)/documents";
        this.base = origin + "/v1/" + root;
        this.headers = Map.of("Authorization", "Bearer " + token);
    }

    public static Firestore live(GoogleHttp http, String projectId, String token) {
        return new Firestore(http, "https://firestore.googleapis.com", projectId, token);
    }

    /** The local emulator, past the rules like a service account. */
    public static Firestore emulator(GoogleHttp http, String host, String projectId) {
        return new Firestore(http, "http://" + host, projectId, "owner");
    }

    /** [version] changes with every write to the document. */
    public record Doc(Map<String, Object> data, String version) {}

    /**
     * Sets the given fields and leaves the others. [version] is what the
     * document must still be: null for "doesn't exist yet".
     */
    public record Write(String path, Map<String, Object> fields, String version) {}

    public Optional<Doc> get(String path) {
        var answer = http.send("GET", base + "/" + path, headers, null);
        if (answer.status() == 404) return Optional.empty();
        var doc = answer.orFail("Reading " + path);
        return Optional.of(new Doc(decode(doc.path("fields")), doc.path("updateTime").asString()));
    }

    /** False when a document changed since it was read; nothing is written then. */
    public boolean commit(List<Write> writes) {
        var body = nodes.objectNode();
        var list = body.putArray("writes");
        for (var w : writes) {
            var write = list.addObject();
            write.putObject("update").put("name", root + "/" + w.path()).set("fields", encodeAll(w.fields()));
            var mask = write.putObject("updateMask").putArray("fieldPaths");
            w.fields().keySet().forEach(mask::add);
            var condition = write.putObject("currentDocument");
            if (w.version() == null) condition.put("exists", false);
            else condition.put("updateTime", w.version());
        }
        var answer = http.send("POST", base + ":commit", headers, body);
        var reason = answer.body().path("error").path("status").asString("");
        if (List.of("FAILED_PRECONDITION", "ALREADY_EXISTS", "ABORTED", "NOT_FOUND").contains(reason)) {
            return false;
        }
        answer.orFail("Writing to Firestore");
        return true;
    }

    private static ObjectNode encodeAll(Map<?, ?> map) {
        var fields = nodes.objectNode();
        map.forEach((k, v) -> fields.set(k.toString(), encode(v)));
        return fields;
    }

    private static ObjectNode encode(Object value) {
        var node = nodes.objectNode();
        if (value instanceof String s) return node.put("stringValue", s);
        if (value instanceof Boolean b) return node.put("booleanValue", b);
        if (value instanceof Number n) return node.put("integerValue", Long.toString(n.longValue()));
        if (value instanceof Instant t) return node.put("timestampValue", t.toString());
        if (value instanceof Map<?, ?> m) {
            node.putObject("mapValue").set("fields", encodeAll(m));
            return node;
        }
        throw new JobFailure("Not a Firestore value: " + value);
    }

    private static Map<String, Object> decode(JsonNode fields) {
        var map = new LinkedHashMap<String, Object>();
        for (var e : fields.properties()) map.put(e.getKey(), value(e.getValue()));
        return map;
    }

    private static Object value(JsonNode node) {
        for (var e : node.properties()) {
            var v = e.getValue();
            return switch (e.getKey()) {
                case "integerValue" -> Long.parseLong(v.asString());
                case "doubleValue" -> v.asDouble();
                case "booleanValue" -> v.asBoolean();
                case "timestampValue" -> Instant.parse(v.asString());
                case "mapValue" -> decode(v.path("fields"));
                case "arrayValue" -> {
                    var list = new ArrayList<Object>();
                    v.path("values").forEach(x -> list.add(value(x)));
                    yield list;
                }
                case "nullValue" -> null;
                default -> v.asString();
            };
        }
        return null;
    }
}
