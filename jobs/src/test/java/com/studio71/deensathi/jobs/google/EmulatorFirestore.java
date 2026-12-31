package com.studio71.deensathi.jobs.google;

import static org.assertj.core.api.Assertions.assertThat;

import com.studio71.deensathi.jobs.google.Firestore.Doc;
import com.studio71.deensathi.jobs.google.Firestore.Write;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.List;
import java.util.Map;
import tools.jackson.databind.json.JsonMapper;

/** The local emulator with shortcuts for tests. */
public class EmulatorFirestore {
    private static final String PROJECT = "demo-deensathi";
    private final String host = System.getenv("FIRESTORE_EMULATOR_HOST");
    public final Firestore firestore;

    public EmulatorFirestore(JsonMapper json) {
        firestore = Firestore.emulator(new GoogleHttp(json), host, PROJECT);
    }

    public void clear() throws Exception {
        var url = "http://" + host + "/emulator/v1/projects/" + PROJECT + "/databases/(default)/documents";
        HttpClient.newHttpClient()
                .send(HttpRequest.newBuilder(URI.create(url)).DELETE().build(), HttpResponse.BodyHandlers.discarding());
    }

    public void write(String path, Map<String, Object> fields) {
        var version = firestore.get(path).map(Doc::version).orElse(null);
        assertThat(firestore.commit(List.of(new Write(path, fields, version)))).isTrue();
    }

    public Object field(String path, String name) {
        return firestore.get(path).orElseThrow().data().get(name);
    }
}
