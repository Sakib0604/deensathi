package com.studio71.deensathi.jobs;

import com.studio71.deensathi.jobs.backup.Backup;
import com.studio71.deensathi.jobs.banner.PublishBanner;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.GoogleHttp;
import com.studio71.deensathi.jobs.google.Messaging;
import com.studio71.deensathi.jobs.google.Monitoring;
import com.studio71.deensathi.jobs.google.RemoteConfig;
import com.studio71.deensathi.jobs.google.ServiceAccount;
import com.studio71.deensathi.jobs.prayer.PublishPrayerTimes;
import com.studio71.deensathi.jobs.push.PushCheck;
import com.studio71.deensathi.jobs.push.SendPush;
import com.studio71.deensathi.jobs.switches.PublishSwitches;
import com.studio71.deensathi.jobs.switches.SwitchCatalog;
import com.studio71.deensathi.jobs.switches.SwitchTemplate;
import com.studio71.deensathi.jobs.usage.CheckUsage;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.ExitCodeGenerator;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

/** Reads the command line and runs one job against one project. */
@Component
class JobRunner implements ApplicationRunner, ExitCodeGenerator {
    private static final Logger log = LoggerFactory.getLogger(JobRunner.class);
    private static final String KEY_VARIABLE = "FIREBASE_SERVICE_ACCOUNT";

    private final JobsProperties properties;
    private final JsonMapper json;
    private int exitCode;

    JobRunner(JobsProperties properties, JsonMapper json) {
        this.properties = properties;
        this.json = json;
    }

    @Override
    public void run(ApplicationArguments args) {
        if (args.getNonOptionArgs().isEmpty() && args.getOptionNames().isEmpty()) {
            return; // the context starts without a job in tests
        }
        try {
            var names = args.getNonOptionArgs();
            var dryRun = args.containsOption("dry-run");
            switch (names.size() == 1 ? names.get(0) : "") {
                case "publish-switches" -> publishSwitches(target(args), dryRun);
                case "publish-prayer-times" -> publishPrayerTimes(target(args), dryRun);
                case "publish-banner" -> publishBanner(target(args), dryRun);
                case "back-up" -> backUp(target(args), file(args), dryRun);
                case "restore-backup" -> restoreBackup(target(args), file(args), dryRun);
                case "check-usage" -> checkUsage(target(args));
                case "send-push" -> sendPush(target(args), dryRun);
                default -> throw new JobFailure(
                        "Unknown job. Known: publish-switches, publish-prayer-times, publish-banner, send-push,"
                                + " back-up, restore-backup, check-usage");
            }
        } catch (JobFailure e) {
            log.error(e.getMessage());
            exitCode = 1;
        }
    }

    private JobsProperties.Target target(ApplicationArguments args) {
        var names = args.getOptionValues("target");
        var target = names == null || names.size() != 1 ? null : properties.targets().get(names.get(0));
        if (target == null) {
            throw new JobFailure("Say --target=staging or --target=prod");
        }
        return target;
    }

    private Path file(ApplicationArguments args) {
        var names = args.getOptionValues("file");
        if (names == null || names.size() != 1 || names.get(0).isBlank()) {
            throw new JobFailure("Say which file: --file=...");
        }
        return Path.of(names.get(0));
    }

    private static String variable(String name) {
        var value = System.getenv(name);
        if (value == null || value.isBlank()) throw new JobFailure(name + " is not set");
        return value;
    }

    private record Project(
            Firestore firestore, RemoteConfig remoteConfig, Messaging messaging, Monitoring monitoring) {}

    private Project connect(JobsProperties.Target target) {
        var key = variable(KEY_VARIABLE);
        var http = new GoogleHttp(json);
        var account = ServiceAccount.parse(key, json);
        if (!account.projectId().equals(target.projectId())) {
            throw new JobFailure("The key is for another project than " + target.projectId());
        }
        var token = account.accessToken(http);
        return new Project(
                Firestore.live(http, target.projectId(), token),
                new RemoteConfig(http, RemoteConfig.LIVE, target.projectId(), token),
                new Messaging(http, Messaging.LIVE, target.projectId(), token),
                new Monitoring(http, Monitoring.LIVE, target.projectId(), token));
    }

    private void backUp(JobsProperties.Target target, Path file, boolean dryRun) {
        var publicKey = variable("BACKUP_PUBLIC_KEY");
        var bytes = new Backup(connect(target).firestore(), json, target.projectId()).save(publicKey, Instant.now());
        if (dryRun) return;
        try {
            Files.write(file, bytes, StandardOpenOption.CREATE_NEW);
        } catch (IOException e) {
            throw new JobFailure("Can't write " + file + " (is it there already?)");
        }
    }

    /** Only by hand, on the owner's computer: the private key is nowhere else. */
    private void restoreBackup(JobsProperties.Target target, Path file, boolean dryRun) {
        var keyFile = Path.of(variable("BACKUP_PRIVATE_KEY_FILE"));
        byte[] bytes;
        String privateKey;
        try {
            bytes = Files.readAllBytes(file);
            privateKey = Files.readString(keyFile);
        } catch (IOException e) {
            throw new JobFailure("Can't read the backup or the private key file");
        }
        new Backup(connect(target).firestore(), json, target.projectId()).restore(bytes, privateKey, dryRun);
    }

    private void checkUsage(JobsProperties.Target target) {
        new CheckUsage(connect(target).monitoring(), Instant.now()).run();
    }

    private void sendPush(JobsProperties.Target target, boolean dryRun) {
        var project = connect(target);
        new SendPush(project.firestore(), project.messaging(), new PushCheck(json), Instant::now).run(dryRun);
    }

    private void publishBanner(JobsProperties.Target target, boolean dryRun) {
        var project = connect(target);
        var today = LocalDate.now(ZoneId.of("Asia/Dhaka"));
        new PublishBanner(project.firestore(), project.remoteConfig(), json, today).run(dryRun);
    }

    private void publishPrayerTimes(JobsProperties.Target target, boolean dryRun) {
        var project = connect(target);
        var today = LocalDate.now(ZoneId.of("Asia/Dhaka"));
        new PublishPrayerTimes(project.firestore(), project.remoteConfig(), json, today).run(dryRun);
    }

    private void publishSwitches(JobsProperties.Target target, boolean dryRun) {
        var project = connect(target);
        var catalog = SwitchCatalog.load(json);
        new PublishSwitches(
                        project.firestore(),
                        project.remoteConfig(),
                        catalog,
                        new SwitchTemplate(catalog, target.appIds(), json))
                .run(dryRun);
    }

    @Override
    public int getExitCode() {
        return exitCode;
    }
}
