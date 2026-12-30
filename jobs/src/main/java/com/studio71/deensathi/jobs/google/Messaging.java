package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.time.Duration;
import java.util.Map;
import tools.jackson.databind.node.JsonNodeFactory;
import tools.jackson.databind.node.ObjectNode;

/** Firebase Cloud Messaging: one notification to everyone on a topic. */
public class Messaging {
    public static final String LIVE = "https://fcm.googleapis.com";

    private final GoogleHttp http;
    private final String url;
    private final Map<String, String> headers;

    public Messaging(GoogleHttp http, String origin, String projectId, String token) {
        this.http = http;
        this.url = origin + "/v1/projects/" + projectId + "/messages:send";
        this.headers = Map.of("Authorization", "Bearer " + token);
    }

    /** [route] is the screen a tap opens, "" for none; phones offline longer than [lifetime] never get it. */
    public record Notification(String topic, String title, String body, String route, Duration lifetime) {}

    /** Asks Google whether it would take the message; sends nothing. */
    public void check(Notification n) {
        http.send("POST", url, headers, body(n).put("validate_only", true)).orFail("Checking the message");
    }

    public void send(Notification n) {
        var id = http.send("POST", url, headers, body(n)).orFail("Sending").path("name").asString("");
        if (id.isEmpty()) throw new JobFailure("Google didn't confirm the message");
    }

    private static ObjectNode body(Notification n) {
        var body = JsonNodeFactory.instance.objectNode();
        var message = body.putObject("message").put("topic", n.topic());
        message.putObject("notification").put("title", n.title()).put("body", n.body());
        if (!n.route().isEmpty()) message.putObject("data").put("route", n.route());
        message.putObject("android").put("ttl", n.lifetime().toSeconds() + "s");
        return body;
    }
}
