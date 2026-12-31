package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.node.JsonNodeFactory;
import tools.jackson.databind.node.ObjectNode;

/** Firestore over REST: single documents, all-or-nothing writes, and whole collections. */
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

    /** A document as Google sends it, so nothing about its values is lost. */
    public record Raw(String path, JsonNode fields) {}

    /** How many documents a collection has; costs one read per thousand. */
    public long count(String collection) {
        var slash = collection.lastIndexOf('/');
        var parent = slash < 0 ? "" : "/" + collection.substring(0, slash);
        var query = nodes.objectNode();
        var inner = query.putObject("structuredAggregationQuery");
        inner.putObject("structuredQuery").putArray("from").addObject()
                .put("collectionId", collection.substring(slash + 1));
        inner.putArray("aggregations").addObject().put("alias", "n").putObject("count");
        var body = http.send("POST", base + parent + ":runAggregationQuery", headers, query)
                .orFail("Counting " + collection);
        var n = body.path(0).at("/result/aggregateFields/n/integerValue").asString("");
        if (n.isEmpty()) throw new JobFailure("Counting " + collection + " gave no number");
        return Long.parseLong(n);
    }

    /** Every document of a collection, without what lies below them. */
    public List<Raw> all(String collection) {
        var found = new ArrayList<Raw>();
        var token = "";
        do {
            var url = base + "/" + collection + "?pageSize=300"
                    + (token.isEmpty() ? "" : "&pageToken=" + URLEncoder.encode(token, StandardCharsets.UTF_8));
            var page = http.send("GET", url, headers, null).orFail("Reading " + collection);
            for (var doc : page.path("documents")) {
                var name = doc.path("name").asString();
                found.add(new Raw(name.substring(root.length() + 1), doc.path("fields")));
            }
            token = page.path("nextPageToken").asString("");
        } while (!token.isEmpty());
        return found;
    }

    /** Writes only those that don't exist (at most 500); returns how many. */
    public int addMissing(List<Raw> docs) {
        var body = nodes.objectNode();
        var writes = body.putArray("writes");
        for (var doc : docs) {
            var write = writes.addObject();
            var fields = doc.fields().isObject() ? doc.fields() : nodes.objectNode();
            write.putObject("update").put("name", root + "/" + doc.path()).set("fields", fields);
            write.putObject("currentDocument").put("exists", false);
        }
        var answer = http.send("POST", base + ":batchWrite", headers, body).orFail("Writing to Firestore");
        var statuses = answer.path("status");
        if (statuses.size() != docs.size()) throw new JobFailure("Firestore didn't say what it wrote");
        var written = 0;
        for (var i = 0; i < docs.size(); i++) {
            switch (statuses.path(i).path("code").asInt(0)) {
                case 0 -> written++;
                case 6, 9 -> {} // it exists
                default -> throw new JobFailure("Writing " + docs.get(i).path() + " failed: "
                        + statuses.path(i).path("message").asString());
            }
        }
        return written;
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
