package com.studio71.deensathi.jobs.usage;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.studio71.deensathi.jobs.google.GoogleHttp;
import com.studio71.deensathi.jobs.google.Monitoring;
import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class CheckUsageTest {
    private static final Instant NOW = Instant.parse("2027-01-20T07:45:00Z");

    private HttpServer server;
    private int status = 200;
    private Map<String, String> answers = Map.of();
    private final List<String> queries = new ArrayList<>();

    /** Answers like Google's monitoring, on this computer. */
    @BeforeEach
    void start() throws Exception {
        server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/v3/projects/p/timeSeries", exchange -> {
            var query = exchange.getRequestURI().getQuery();
            queries.add(query);
            var body = answers.entrySet().stream()
                    .filter(e -> query.contains("/" + e.getKey() + "_ops_count\""))
                    .map(Map.Entry::getValue)
                    .findFirst()
                    .orElse("{}")
                    .getBytes(StandardCharsets.UTF_8);
            exchange.sendResponseHeaders(status, body.length);
            exchange.getResponseBody().write(body);
            exchange.close();
        });
        server.start();
    }

    @AfterEach
    void stop() {
        server.stop(0);
    }

    private static String points(int... values) {
        var points = new ArrayList<String>();
        for (var v : values) points.add("{\"value\": {\"int64Value\": \"" + v + "\"}}");
        return "{\"timeSeries\": [{\"points\": " + points + "}]}";
    }

    private void run() {
        var http = new GoogleHttp(JsonMapper.builder().build());
        var origin = "http://127.0.0.1:" + server.getAddress().getPort();
        new CheckUsage(new Monitoring(http, origin, "p", "token"), NOW).run();
    }

    @Test
    void quietBelowTheAlertAndFailsAbove() {
        assertThatCode(this::run).doesNotThrowAnyException(); // a quiet project has no numbers
        answers = Map.of("read", points(29_999), "write", points(100));
        assertThatCode(this::run).doesNotThrowAnyException();
        answers = Map.of("read", points(20_000, 10_000), "write", points(100));
        assertThatThrownBy(this::run)
                .hasMessageContaining("reads: 30,000 of 50,000 (60%)")
                .hasMessageNotContaining("writes");
        assertThat(queries).allMatch(q -> q.contains("interval.startTime=2027-01-19T08:00:00Z")
                && q.contains("interval.endTime=2027-01-20T07:45:00Z")
                && q.contains("alignmentPeriod=85500s"));
    }

    @Test
    void saysWhatIsMissingWithoutTheRole() {
        status = 403;
        assertThatThrownBy(this::run).hasMessageContaining("Monitoring Viewer");
    }

    @Test
    void checksAWholeFreeDayInWinterAndSummer() {
        // Winter: 15 minutes before the reset, and when GitHub starts late.
        var winter = CheckUsage.dayToCheck(NOW);
        assertThat(winter.from()).isEqualTo("2027-01-19T08:00:00Z");
        assertThat(winter.to()).isEqualTo(NOW);
        var late = CheckUsage.dayToCheck(Instant.parse("2027-01-20T08:30:00Z"));
        assertThat(late.from()).isEqualTo("2027-01-19T08:00:00Z");
        assertThat(late.to()).isEqualTo("2027-01-20T08:00:00Z");
        // Summer: the reset was 45 minutes ago.
        var summer = CheckUsage.dayToCheck(Instant.parse("2027-07-20T07:45:00Z"));
        assertThat(summer.from()).isEqualTo("2027-07-19T07:00:00Z");
        assertThat(summer.to()).isEqualTo("2027-07-20T07:00:00Z");
    }
}
