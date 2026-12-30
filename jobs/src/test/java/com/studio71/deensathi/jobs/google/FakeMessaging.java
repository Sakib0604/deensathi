package com.studio71.deensathi.jobs.google;

import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Answers like Firebase Cloud Messaging, on this computer. */
public class FakeMessaging implements AutoCloseable {
    private final HttpServer server;
    private final JsonMapper json;
    public final List<JsonNode> sent = new ArrayList<>();
    public int checks;

    /** Google's check refuses everything. */
    public boolean refusesCheck;

    /** Sending to this topic fails. */
    public String brokenTopic = "";

    /** Runs once, when Google checks a message. */
    public Runnable meanwhile = () -> {};

    public FakeMessaging(JsonMapper json) {
        this.json = json;
        try {
            server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        server.createContext("/v1/projects/p/messages:send", exchange -> {
            var body = json.readTree(exchange.getRequestBody().readAllBytes());
            var isCheck = body.path("validate_only").asBoolean(false);
            var topic = body.path("message").path("topic").asString("");
            var isRefused = isCheck ? refusesCheck : topic.equals(brokenTopic);
            if (isCheck) {
                checks++;
                meanwhile.run();
                meanwhile = () -> {};
            } else if (!isRefused) {
                sent.add(body.path("message"));
            }
            var answer = (isRefused ? "{\"error\":{\"message\":\"not today\"}}" : "{\"name\":\"projects/p/messages/1\"}")
                    .getBytes(StandardCharsets.UTF_8);
            exchange.sendResponseHeaders(isRefused ? 400 : 200, answer.length);
            exchange.getResponseBody().write(answer);
            exchange.close();
        });
        server.start();
    }

    public Messaging client() {
        return new Messaging(new GoogleHttp(json), "http://127.0.0.1:" + server.getAddress().getPort(), "p", "token");
    }

    @Override
    public void close() {
        server.stop(0);
    }
}
