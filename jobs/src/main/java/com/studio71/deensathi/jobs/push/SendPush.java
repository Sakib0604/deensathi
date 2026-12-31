package com.studio71.deensathi.jobs.push;

import com.studio71.deensathi.jobs.JobFailure;
import com.studio71.deensathi.jobs.google.Firestore;
import com.studio71.deensathi.jobs.google.Firestore.Doc;
import com.studio71.deensathi.jobs.google.Firestore.Write;
import com.studio71.deensathi.jobs.google.Messaging;
import com.studio71.deensathi.jobs.google.Messaging.Notification;
import com.studio71.deensathi.jobs.push.PushCheck.Message;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Supplier;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Sends the message the owner queued in the admin panel.
 *
 * <p>A message can't be taken back, so unlike the publishing jobs this one
 * never tries again by itself: it marks the message "sending" first, and a
 * later run that finds that mark reports it instead of sending twice.
 */
public class SendPush {
    private static final Logger log = LoggerFactory.getLogger(SendPush.class);
    private static final String QUEUE = "admin/pushQueue";
    private static final ZoneId BANGLADESH = ZoneId.of("Asia/Dhaka");

    // GitHub may start a run hours late. Nothing goes out near Iftar, at
    // Taraweeh or at night, and phones that were off don't get it then.
    private static final LocalTime FROM = LocalTime.of(9, 0);
    private static final LocalTime UNTIL = LocalTime.of(17, 30);
    private static final LocalTime EXPIRES = LocalTime.of(19, 0);

    private final Firestore firestore;
    private final Messaging messaging;
    private final PushCheck check;
    private final Supplier<Instant> clock;

    public SendPush(Firestore firestore, Messaging messaging, PushCheck check, Supplier<Instant> clock) {
        this.firestore = firestore;
        this.messaging = messaging;
        this.check = check;
        this.clock = clock;
    }

    public void run(boolean dryRun) {
        var found = firestore.get(QUEUE);
        var state = found.map(d -> d.data().get("state")).orElse("");
        if ("sending".equals(state)) {
            throw failed(
                    found.orElseThrow(),
                    "An earlier run stopped in the middle. Some phones may have the message; it wasn't sent again.",
                    dryRun);
        }
        if (!"queued".equals(state)) {
            log.info("No message to send");
            return;
        }
        var request = found.orElseThrow();
        var now = clock.get();
        var checked = check.check(request.data(), now);
        if (checked.problem().isPresent()) throw failed(request, checked.problem().get(), dryRun);

        var time = now.atZone(BANGLADESH);
        if (time.toLocalTime().isBefore(FROM) || time.toLocalTime().isAfter(UNTIL)) {
            // Still queued: the next run in time sends it.
            throw new JobFailure("Messages only go out from 9 AM to 5:30 PM in Bangladesh; this one stays queued");
        }
        var lifetime = Duration.between(time, time.with(EXPIRES));
        var notifications = notifications(checked.message(), lifetime);
        log.info("{}{}", dryRun ? "Would send: " : "Sending: ", describe(checked.message()));
        try {
            notifications.forEach(messaging::check);
        } catch (JobFailure e) {
            throw failed(request, "Nothing was sent. " + e.getMessage(), dryRun);
        }
        if (dryRun) return;

        if (!firestore.commit(List.of(new Write(QUEUE, Map.of("state", "sending"), request.version())))) {
            throw new JobFailure("The message was changed just now; nothing was sent");
        }
        send(notifications, checked.message());
    }

    private void send(List<Notification> notifications, Message message) {
        var sent = new ArrayList<String>();
        String problem = null;
        for (var n : notifications) {
            try {
                messaging.send(n);
                sent.add(n.topic());
            } catch (JobFailure e) {
                problem = "Sent to: " + (sent.isEmpty() ? "nobody for sure" : String.join(", ", sent)) + ". "
                        + n.topic() + ": " + e.getMessage();
                break;
            }
        }
        var writes = new ArrayList<Write>();
        // Only this job can change a message that is being sent.
        var version = firestore.get(QUEUE).map(Doc::version).orElse(null);
        writes.add(new Write(
                QUEUE,
                problem == null ? Map.of("state", "sent") : Map.of("state", "failed", "problem", problem),
                version));
        if (!sent.isEmpty()) {
            writes.add(new Write(
                    "admin/audit/entries/" + UUID.randomUUID(),
                    Map.of(
                            "action", "sendMessage",
                            "targetId", "push",
                            "actorUid", "job",
                            "actorRole", "job",
                            "detail", String.join(", ", sent) + ": " + describe(message),
                            "at", clock.get()),
                    null));
        }
        if (!firestore.commit(writes)) {
            throw new JobFailure("The message went out, but writing that down failed");
        }
        if (problem != null) throw new JobFailure(problem);
        log.info("Sent");
    }

    private static List<Notification> notifications(Message message, Duration lifetime) {
        var list = new ArrayList<Notification>();
        message.texts().forEach((language, text) -> list.add(
                new Notification("lang-" + language, text.title(), text.body(), message.route(), lifetime)));
        return list;
    }

    private JobFailure failed(Doc request, String problem, boolean dryRun) {
        if (!dryRun
                && !firestore.commit(List.of(
                        new Write(QUEUE, Map.of("state", "failed", "problem", problem), request.version())))) {
            return new JobFailure("The message was changed just now; nothing was sent");
        }
        return new JobFailure(problem); // a failed run, so GitHub tells the owner
    }

    private static String describe(Message message) {
        var titles = message.texts().values().stream().map(t -> "“" + t.title() + "”").toList();
        return String.join(" / ", titles) + (message.route().isEmpty() ? "" : ", opens " + message.route());
    }
}
