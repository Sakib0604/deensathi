package com.studio71.deensathi.jobs;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

/**
 * Command-line jobs, run by GitHub Actions; there is no server.
 *
 * <pre>java -jar deensathi-jobs.jar publish-switches --target=staging [--dry-run]</pre>
 */
@SpringBootApplication
@ConfigurationPropertiesScan
public class JobsApplication {
    public static void main(String[] args) {
        System.exit(SpringApplication.exit(SpringApplication.run(JobsApplication.class, args)));
    }
}
