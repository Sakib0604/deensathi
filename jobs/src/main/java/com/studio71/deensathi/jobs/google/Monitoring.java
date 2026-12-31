package com.studio71.deensathi.jobs.google;

import com.studio71.deensathi.jobs.JobFailure;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.Map;

/** Google's own numbers about the project. */
public class Monitoring {
    public static final String LIVE = "https://monitoring.googleapis.com";

    private final GoogleHttp http;
    private final String url;
    private final Map<String, String> headers;

    public Monitoring(GoogleHttp http, String origin, String projectId, String token) {
        this.http = http;
        this.url = origin + "/v3/projects/" + projectId + "/timeSeries";
        this.headers = Map.of("Authorization", "Bearer " + token);
    }

    /** What a counter added up to; 0 when nothing was counted. */
    public long sum(String metric, Instant from, Instant to) {
        var query = url
                + "?filter=" + encode("metric.type=\"" + metric + "\"")
                + "&interval.startTime=" + encode(from.toString())
                + "&interval.endTime=" + encode(to.toString())
                + "&aggregation.alignmentPeriod=" + Duration.between(from, to).toSeconds() + "s"
                + "&aggregation.perSeriesAligner=ALIGN_SUM"
                + "&aggregation.crossSeriesReducer=REDUCE_SUM";
        var answer = http.send("GET", query, headers, null);
        if (answer.status() == 403) {
            throw new JobFailure("Not allowed to read the usage: switch on the Cloud Monitoring API and give the"
                    + " service account the role Monitoring Viewer (jobs/README.md)");
        }
        var sum = 0L;
        for (var series : answer.orFail("Reading the usage").path("timeSeries")) {
            for (var point : series.path("points")) {
                sum += Long.parseLong(point.at("/value/int64Value").asString("0"));
            }
        }
        return sum;
    }

    private static String encode(String text) {
        return URLEncoder.encode(text, StandardCharsets.UTF_8);
    }
}
