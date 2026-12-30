package com.studio71.deensathi.jobs;

import java.util.Map;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("jobs")
public record JobsProperties(Map<String, Target> targets) {

    /** One Firebase project and its apps: platform name to Firebase app id. */
    public record Target(String projectId, Map<String, String> appIds) {}
}
