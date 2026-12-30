package com.studio71.deensathi.jobs;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import tools.jackson.databind.json.JsonMapper;

@SpringBootTest
class JobsApplicationTest {
    @Autowired JobsProperties properties;
    @Autowired JsonMapper json;
    @Autowired JobRunner runner;

    @Test
    void projectsAndAppIdsAreTheAppsOwn() throws Exception {
        var dart = json.readTree(Files.readString(Path.of("../firebase.json"))).at("/flutter/platforms/dart");
        for (var flavor : properties.targets().keySet()) {
            var options = dart.path("lib/firebase_options_" + flavor + ".dart");
            var target = properties.targets().get(flavor);
            assertThat(target.projectId()).isEqualTo(options.path("projectId").asString());
            for (var platform : new String[] {"android", "web"}) {
                assertThat(target.appIds().get(platform))
                        .isEqualTo(options.path("configurations").path(platform).asString());
            }
        }
        assertThat(properties.targets()).containsOnlyKeys("staging", "prod");
    }

    @Test
    void anythingUnclearOnTheCommandLineFails() {
        for (var args : new String[][] {
            {"publish"}, {"publish-switches"}, {"publish-switches", "--target=other"}, {"--target=staging"},
        }) {
            var fresh = new JobRunner(properties, json);
            fresh.run(new DefaultApplicationArguments(args));
            assertThat(fresh.getExitCode()).isEqualTo(1);
        }
        assertThat(runner.getExitCode()).isZero();
    }
}
