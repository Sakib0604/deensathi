# Jobs

Command-line jobs in Spring Boot, run by GitHub Actions. There is no server.

| Job | Workflow | What it does |
|---|---|---|
| `publish-prayer-times` | `publish-config.yml` | Publishes prayer times that one person drafted and another approved in the admin panel (offsets within ±5 minutes, 1 Ramadan within a day of the calculated date) |
| `publish-switches` | `publish-config.yml` | Checks what the owner queued in the admin panel, then updates Remote Config, `config/flags` and the audit log |
| `publish-banner` | `publish-config.yml` | Publishes the short message the owner queued for Home, or takes it away |
| `send-push` | `send-push.yml` | Sends the queued message at 4:40 PM, only between 9 AM and 5:30 PM in Bangladesh, and never twice |

## Set up once per project

Step by step for staging: [docs/staging-setup.md](../docs/staging-setup.md).

1. In Google Cloud, create a service account with only the roles
   **Cloud Datastore User**, **Firebase Remote Config Admin** and **Firebase
   Cloud Messaging API Admin**, and a JSON key.
2. In GitHub, create the environments `staging` and `prod`, each with the
   secret `FIREBASE_SERVICE_ACCOUNT` holding that project's key. Limit `prod`
   to the `main` branch.

Until then the nightly run only leaves a warning. Scheduled runs start once the
workflow is on the repository's default branch.

## Try it here

Tests: `jobs/gradlew -p jobs test`; with the Firestore emulator:
`firebase/test/run.sh`. To see what would be published, without changing
anything, put the key in the variable `FIREBASE_SERVICE_ACCOUNT` and run
`java -jar jobs/build/libs/deensathi-jobs.jar publish-switches --target=staging --dry-run`.
