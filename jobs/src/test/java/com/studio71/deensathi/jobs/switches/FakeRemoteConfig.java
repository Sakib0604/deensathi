package com.studio71.deensathi.jobs.switches;

import com.studio71.deensathi.jobs.google.GoogleHttp;
import com.studio71.deensathi.jobs.google.RemoteConfig;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.zip.GZIPOutputStream;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

/** Answers like Google's Remote Config, on this computer. */
class FakeRemoteConfig implements AutoCloseable {
    private final HttpServer server;
    private final JsonMapper json;
    ObjectNode template;
    int version = 1;
    int checks;

    /** Runs once, between a read and the next publishing. */
    Runnable meanwhile = () -> {};

    /** Google's check refuses the next template. */
    boolean refuses;

    FakeRemoteConfig(JsonMapper json) {
        this.json = json;
        this.template = json.createObjectNode();
        try {
            server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        server.createContext("/v1/projects/p/remoteConfig", this::answer);
        server.start();
    }

    RemoteConfig client() {
        return new RemoteConfig(
                new GoogleHttp(json), "http://127.0.0.1:" + server.getAddress().getPort(), "p", "token");
    }

    private void answer(HttpExchange exchange) throws IOException {
        if (exchange.getRequestMethod().equals("GET")) {
            send(exchange, 200, template);
            meanwhile.run();
            meanwhile = () -> {};
            return;
        }
        var sent = (ObjectNode) json.readTree(exchange.getRequestBody().readAllBytes());
        if (!("etag-" + version).equals(exchange.getRequestHeaders().getFirst("If-Match"))) {
            send(exchange, 412, json.createObjectNode());
        } else if (refuses) {
            var error = json.createObjectNode();
            error.putObject("error").put("message", "bad condition");
            send(exchange, 400, error);
        } else if ("validate_only=true".equals(exchange.getRequestURI().getQuery())) {
            checks++;
            send(exchange, 200, sent);
        } else {
            template = sent;
            template.putObject("version").put("versionNumber", Integer.toString(++version));
            send(exchange, 200, template);
        }
    }

    private void send(HttpExchange exchange, int status, ObjectNode body) throws IOException {
        var bytes = new ByteArrayOutputStream();
        try (var out = new GZIPOutputStream(bytes)) {
            out.write(body.toString().getBytes(StandardCharsets.UTF_8));
        }
        exchange.getResponseHeaders().add("ETag", "etag-" + version);
        exchange.getResponseHeaders().add("Content-Encoding", "gzip");
        exchange.sendResponseHeaders(status, bytes.size());
        exchange.getResponseBody().write(bytes.toByteArray());
        exchange.close();
    }

    @Override
    public void close() {
        server.stop(0);
    }
}
