# Try the admin panel on staging

How to use the panel, the security rules and the jobs with the real staging
project (`deen-sathi-staging`). Everything runs from your computer; only parts
7 and 8 need GitHub or a phone. It costs nothing: stay on the Spark plan and
don't add a card. Nothing here touches the prod project.

You need:

- the Google account that owns the Firebase project
- a second Google account, to approve prayer times
- this repository on the branch `feat/admin-users`, or on `dev` once the three
  admin pull requests are merged

Run every command in the repository's folder. Menu names in the consoles
change now and then; the search box at the top of each console finds them.

## 1. Sign in to Firebase on this computer

```bash
firebase login --reauth
```

```bash
firebase apps:list --project deen-sathi-staging
```

**You should see** one Android app and one web app.

## 2. Firebase console: sign-in and database

Open <https://console.firebase.google.com/project/deen-sathi-staging>.

**Sign-in** (Authentication › Sign-in method; press *Get started* first if you
see it):

1. Enable **Google**. Choose a support email and save.
2. Enable **Anonymous** and save. The app uses it for Group Khatm.
3. In Authentication › Settings › Authorized domains, check that `localhost`
   is in the list. If not, add it.

**Database** (Firestore › *Create database*). Skip this if a database is
already there; just check its location.

1. If you are asked for an edition, choose **Standard**. Keep the database id
   `(default)`.
2. Location: **`asia-south1` (Mumbai)**. This can never be changed.
3. Choose **Production mode**, then create.

## 3. Upload the security rules

This replaces the rules of the staging database with
`firebase/firestore.rules`. Check that the command says `staging`.

```bash
firebase deploy --only firestore:rules --project deen-sathi-staging
```

**You should see** "Deploy complete!".

## 4. Two keys

Both are passwords to the project. Keep them outside the repository, never
send them to anyone and never paste them into a chat.

```bash
mkdir -p ~/keys && chmod 700 ~/keys
```

**The admin key**, only for giving people a role:

1. Firebase console › Project settings › Service accounts › *Generate new
   private key*.
2. Move the file to `~/keys/staging-admin.json`.

**The jobs key**, with only the rights the jobs need:

1. Open
   <https://console.cloud.google.com/iam-admin/serviceaccounts?project=deen-sathi-staging>
   and choose *Create service account*. Name: `deensathi-jobs`.
2. Give it exactly these three roles: **Cloud Datastore User**, **Firebase
   Remote Config Admin**, **Firebase Cloud Messaging API Admin**.
3. Open the new account › Keys › Add key › Create new key › JSON.
4. Move the file to `~/keys/staging-jobs.json`.

```bash
chmod 600 ~/keys/*.json
```

## 5. Open the panel and become the owner

```bash
flutter run -d web-server --web-port 8092 -t lib/main_admin_staging.dart
```

1. Wait for "is being served", then open <http://localhost:8092> in your normal
   Chrome. Use `localhost`, not `127.0.0.1`.
2. Choose *Sign in with Google*, with the owner account. **You should see**
   "No access yet". That is right: nobody has a role.
3. In a second terminal, with your own address:

```bash
python3 tool/admin/set_role.py --key ~/keys/staging-admin.json YOU@gmail.com owner
```

4. In the panel, press *Check again*. **You should see** the menu with six
   pages.

Now the second person: open <http://localhost:8092> in a private window, sign
in with the second account, then:

```bash
python3 tool/admin/set_role.py --key ~/keys/staging-admin.json SECOND@gmail.com reviewer
```

After *Check again*, that window shows only Prayer times.

## 6. Try the pages

The panel only writes requests; the jobs carry them out. Build them once:

```bash
jobs/gradlew -p jobs bootJar
```

### Feature switches

1. Owner window › Switches: set Group Khatm to 100% for the web app and the
   Android app, then queue the change.
2. See what would happen. This changes nothing:

```bash
FIREBASE_SERVICE_ACCOUNT="$(cat ~/keys/staging-jobs.json)" java -jar jobs/build/libs/deensathi-jobs.jar publish-switches --target=staging --dry-run
```

3. Publish it:

```bash
FIREBASE_SERVICE_ACCOUNT="$(cat ~/keys/staging-jobs.json)" java -jar jobs/build/libs/deensathi-jobs.jar publish-switches --target=staging
```

4. Press *Refresh* in the panel. **You should see** "Live since …", and an
   entry in the Audit log.

### Group Khatm and moderation

1. Start the app:

```bash
flutter run -d web-server --web-port 8090 -t lib/main_staging.dart
```

2. Open <http://localhost:8090>, finish the first steps, then More › Group
   Khatm. If it isn't there, wait a minute and reload.
3. Create a group and copy the invite link.
4. Open the app in a private window as a second person and join. Paste the
   link into the join screen: the link itself doesn't open yet, because the
   web pages aren't deployed.
5. As the second person, tap the first one and report them.
6. Panel › Reports: open the report, reset the name or block the person, and
   close it. Look at the group in the app again.
7. Panel › Users: paste the invite link and open the group and its members.
8. Panel › Switches › *Stop everything online*. In the app, taking a juz must
   now be refused. Allow it again afterwards.

### Prayer times

1. Owner window › Prayer times: change one district by a minute and send it for
   approval. **You should see** that you can't approve it yourself.
2. Reviewer window: *Refresh*, open the district, approve.
3. Publish:

```bash
FIREBASE_SERVICE_ACCOUNT="$(cat ~/keys/staging-jobs.json)" java -jar jobs/build/libs/deensathi-jobs.jar publish-prayer-times --target=staging
```

4. Choose that district in the staging app. The time has moved by a minute.
5. Undo it the same way: set the minute back to 0, send for approval, approve,
   publish. *Bring back the previous times* only appears from the second
   publishing on, and what it fills in needs sending and approval too.

### Tracker sync

Google sign-in in the **web app** works at once. On **Android** it first needs
the fingerprint of the key this computer signs the staging app with:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android | grep SHA
```

1. Firebase console › Project settings › Your apps › the Android app › *Add
   fingerprint*. Add the SHA-1, then the SHA-256.
2. Download `google-services.json` again and put it in
   `android/app/src/staging/`. It should now contain `"client_type": 3`.
3. Upload the rules again (part 3), then build and install the app again.
4. Owner window › Switches: turn on Google sign-in and Tracker sync, queue and
   publish as above.
5. In the app: More › Account & sync › Continue with Google, then Tracker sync.
   Days can be ticked only in Ramadan. To try it earlier, set the phone's date
   to a day in Ramadan, and back afterwards; if signing in fails with the wrong
   date, sign in first.
6. Do the same in the web app (`flutter run -d chrome -t
   lib/main_staging.dart`) with the same Google account. Ticks from one appear
   in the other when it is opened again.

## 7. A message on a real phone

Messages reach Android only, so the web app won't show one.

1. Connect an Android phone with USB debugging and install the staging app:

```bash
flutter run --flavor staging -t lib/main_staging.dart
```

2. Finish the first steps and allow notifications. Then close the app: with it
   open, the app shows the message itself, which is worth a second try.
3. Panel › Messages: write a short text in the phone's app language, choose a
   screen, queue it.
4. Between 9 AM and 5:30 PM Bangladesh time:

```bash
FIREBASE_SERVICE_ACCOUNT="$(cat ~/keys/staging-jobs.json)" java -jar jobs/build/libs/deensathi-jobs.jar send-push --target=staging
```

5. **You should see** the notification, and a tap opens the chosen screen. The
   first subscription can take a few minutes to work. A message is never sent
   twice, so queue a new one to try again.

## 8. Let GitHub run the jobs

Only after the three admin pull requests are in **`main`**. The older version
there can still publish a switch change that was withdrawn.

1. GitHub › repository › Settings › Environments › New environment: `staging`.
2. Add the environment secret `FIREBASE_SERVICE_ACCOUNT` and paste the whole
   content of `~/keys/staging-jobs.json`. Don't create the secret for `prod`
   yet, and don't use a repository secret: both projects would get this key.
3. Actions › *Publish config* › Run workflow: target `staging`, dry run on.
   Then the same for *Send message*.

From then on the jobs run by themselves: messages at 4:40 PM, switches and
prayer times at 8:37 PM. While `prod` has no key, its part only leaves a
warning.

The repository is public, so **anyone can read the job logs**. They show which
switches changed and the titles of messages, never a key or a user's name.

## 9. Tidy up

- Delete the admin key when nobody needs a role for now: Google Cloud ›
  Service accounts › `firebase-adminsdk…` › Keys, then the file on your
  computer. You can always make a new one.
- Take a role away with `none` instead of `owner` or `reviewer`. An open panel
  can keep working for up to an hour.
- Stop the two `flutter run` commands with `q`.

## When something doesn't work

| What you see | Why, and what to do |
|---|---|
| "Couldn't sign in" | The pop-up was blocked, Google isn't enabled (part 2), or `localhost` isn't an authorized domain |
| "Nobody with this address has signed in" | Sign in to the panel with that account first (part 5) |
| Still "No access yet" | Wrong account in this window; it shows which one is signed in |
| Every page fails to load | The database doesn't exist (part 2) or the rules aren't uploaded (part 3) |
| "The key is for another project" | You used a key from a different project |
| A job answers with "permission" or 403 | One of the three roles is missing; new roles can take a few minutes |
| "Nothing to publish", "No approved prayer times to publish" or "No message to send" | Nothing is queued or approved. Refresh the panel |
| "Messages only go out from 9 AM…" | The message stays queued; run the job again in that time |
| Google Cloud refuses to create a key | A rule of your organization blocks keys (`iam.disableServiceAccountKeyCreation`); its administrator must allow it |

## Not part of this yet

- **The panel on its own web address.** It needs its own Hosting site, separate
  from the one for invite links, and a small change in `firebase.json`.
- **Invite links that open.** The web pages still need a contact address.
- **Prod.** Do the same there only after staging works.
