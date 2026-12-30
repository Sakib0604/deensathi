package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Map;
import java.util.zip.GZIPInputStream;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** JSON over HTTPS for the few Google APIs the jobs use. */
public class GoogleHttp {
    private static final Duration TIMEOUT = Duration.ofSeconds(30);

    private final HttpClient client = HttpClient.newBuilder().connectTimeout(TIMEOUT).build();
    private final JsonMapper json;

    public GoogleHttp(JsonMapper json) {
        this.json = json;
    }

    public record Answer(int status, JsonNode body, String etag) {
        public boolean isOk() {
            return status == 200;
        }

        /** The body, or a failure naming [what] was refused. */
        public JsonNode orFail(String what) {
            if (isOk()) return body;
            throw new JobFailure(what + " failed (" + status + "): "
                    + body.path("error").path("message").asString("no message"));
        }
    }

    public Answer send(String method, String url, Map<String, String> headers, JsonNode body) {
        return send(method, url, headers, "application/json; charset=utf-8", body == null ? "" : body.toString());
    }

    Answer send(String method, String url, Map<String, String> headers, String type, String body) {
        var request = HttpRequest.newBuilder(URI.create(url))
                .timeout(TIMEOUT)
                // Remote Config only sends its ETag with compressed answers.
                .header("Accept-Encoding", "gzip")
                .header("Content-Type", type)
                .method(method, body.isEmpty()
                        ? HttpRequest.BodyPublishers.noBody()
                        : HttpRequest.BodyPublishers.ofString(body));
        headers.forEach(request::header);
        try {
            var response = client.send(request.build(), HttpResponse.BodyHandlers.ofByteArray());
            return new Answer(
                    response.statusCode(),
                    parse(response),
                    response.headers().firstValue("etag").orElse(null));
        } catch (IOException e) {
            throw new JobFailure("No answer from " + URI.create(url).getHost());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new JobFailure("Stopped");
        }
    }

    private JsonNode parse(HttpResponse<byte[]> response) throws IOException {
        var bytes = response.body();
        if (response.headers().firstValue("content-encoding").orElse("").equals("gzip")) {
            try (var in = new GZIPInputStream(new ByteArrayInputStream(bytes))) {
                bytes = in.readAllBytes();
            }
        }
        try {
            return bytes.length == 0 ? json.createObjectNode() : json.readTree(bytes);
        } catch (tools.jackson.core.JacksonException e) {
            return json.createObjectNode(); // an error page, not JSON
        }
    }
}
