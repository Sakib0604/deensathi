package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.util.HashMap;
import java.util.Map;
import tools.jackson.databind.node.ObjectNode;

/** The project's Remote Config template: read it, replace it. */
public class RemoteConfig {
    public static final String LIVE = "https://firebaseremoteconfig.googleapis.com";

    private final GoogleHttp http;
    private final String url;
    private final Map<String, String> headers;

    public RemoteConfig(GoogleHttp http, String origin, String projectId, String token) {
        this.http = http;
        this.url = origin + "/v1/projects/" + projectId + "/remoteConfig";
        this.headers = Map.of("Authorization", "Bearer " + token);
    }

    public record Template(ObjectNode content, String etag) {}

    public Template read() {
        var answer = http.send("GET", url, headers, null);
        var body = answer.orFail("Reading Remote Config");
        if (answer.etag() == null || !(body instanceof ObjectNode content)) {
            throw new JobFailure("Remote Config answered without a version");
        }
        return new Template(content, answer.etag());
    }

    /**
     * Checks [content] with Google first, then publishes it. False when
     * somebody else published since [etag] was read; nothing changes then.
     */
    public boolean publish(ObjectNode content, String etag) {
        return put(content, etag, "?validate_only=true", "Remote Config's check")
                && put(content, etag, "", "Publishing to Remote Config");
    }

    private boolean put(ObjectNode content, String etag, String query, String what) {
        var withVersion = new HashMap<>(headers);
        withVersion.put("If-Match", etag);
        var answer = http.send("PUT", url + query, withVersion, content);
        if (answer.status() == 409 || answer.status() == 412) return false;
        answer.orFail(what);
        return true;
    }
}
