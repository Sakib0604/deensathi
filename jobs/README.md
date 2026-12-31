# Jobs

Command-line jobs in Spring Boot, run by GitHub Actions. There is no server.

| Job | Workflow | What it does |
|---|---|---|
| `publish-prayer-times` | `publish-config.yml` | Publishes prayer times that one person drafted and another approved in the admin panel (offsets within ±5 minutes, 1 Ramadan within a day of the calculated date) |
| `publish-switches` | `publish-config.yml` | Checks what the owner queued in the admin panel, then updates Remote Config, `config/flags` and the audit log |
| `publish-banner` | `publish-config.yml` | Publishes the short message the owner queued for Home, or takes it away |
| `send-push` | `send-push.yml` | Sends the queued message at 4:40 PM, only between 9 AM and 5:30 PM in Bangladesh, and never twice |
| `back-up` | `backup.yml` | Keeps an encrypted copy of the online data for 14 days, without the synced trackers |
| `restore-backup` | by hand only | Puts back what is missing from such a copy |
| `check-usage` | `check-usage.yml` | Fails when Firestore's use passes 60% of a free daily limit |

## Set up once per project

Step by step for staging: [docs/staging-setup.md](../docs/staging-setup.md).

1. In Google Cloud, create a service account with only the roles
   **Cloud Datastore User**, **Firebase Remote Config Admin** and **Firebase
   Cloud Messaging API Admin**, and a JSON key.
2. In GitHub, create the environments `staging` and `prod`, each with the
   secret `FIREBASE_SERVICE_ACCOUNT` holding that project's key. Limit `prod`
   to the `main` branch.

3. For `check-usage`: switch on the **Cloud Monitoring API** in Google Cloud and
   give the service account the role **Monitoring Viewer** too.
4. For `back-up`, see the next section.

Until then the nightly run only leaves a warning. Scheduled runs start once the
workflow is on the repository's default branch.

## Backup

GitHub shows the files of a **public** repository to anyone who is signed in,
so the workflow refuses to run until the repository is private. Check first: on
GitHub's free plan, private repositories may not support environments with their
own secrets, which all jobs here use. Then either the plan or the workflows
(one secret per project instead) have to change.

Make the two keys once, on your own computer:

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out ~/keys/deensathi-backup.pem
```

```bash
openssl pkey -in ~/keys/deensathi-backup.pem -pubout -out ~/keys/deensathi-backup-public.pem
```

Put the text of `deensathi-backup-public.pem` in the variable (not secret)
`BACKUP_PUBLIC_KEY` of both GitHub environments. `deensathi-backup.pem` is the
only thing that opens a backup: keep a second copy in a safe place, never in
GitHub, a chat or an email. Without it every backup is worthless.

To restore, download the file from the workflow run on GitHub, unzip it, put
the project's service account key in `FIREBASE_SERVICE_ACCOUNT` and run:

```bash
BACKUP_PRIVATE_KEY_FILE=~/keys/deensathi-backup.pem java -jar jobs/build/libs/deensathi-jobs.jar restore-backup --target=staging --file=deensathi-staging.backup --dry-run
```

Without `--dry-run` it adds the documents that no longer exist and leaves all
others alone. That includes what people deleted on purpose since then, their
accounts too: delete those again afterwards. Not in a backup: synced trackers
(each phone has its own), sign-in accounts and Remote Config (Firebase keeps
its own history).

## Try it here

Tests: `jobs/gradlew -p jobs test`; with the Firestore emulator:
`firebase/test/run.sh`. To see what would be published, without changing
anything, put the key in the variable `FIREBASE_SERVICE_ACCOUNT` and run
`java -jar jobs/build/libs/deensathi-jobs.jar publish-switches --target=staging --dry-run`.
