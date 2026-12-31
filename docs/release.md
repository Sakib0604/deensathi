# Releasing the Android app and the web app

The parts marked **once** are done a single time.

## 1. Upload key (once)

Google Play signs the app people install. You sign what you upload, with an
*upload key* that only you hold.

```bash
mkdir -p ~/keys && keytool -genkeypair -v -keystore ~/keys/deensathi-upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
```

`keytool` asks for a password. Then create `~/keys/deensathi-upload.properties`
with a text editor:

```
storeFile=deensathi-upload.jks
storePassword=the password you chose
keyAlias=upload
```

Keep a copy of both files and the password in a safe place, never in this
repository, a chat or an email. If you lose the key, Google can replace it on
request (Play Console › App integrity); that takes a few days.

To keep the files elsewhere, set `DEENSATHI_UPLOAD_KEY` to the path of the
`.properties` file.

## 2. Build

1. In `pubspec.yaml` raise the version, e.g. `1.0.0+1` → `1.0.1+2`. Google Play
   refuses a number after `+` that was used before.
2. Merge to `main`, switch to it, and run:

```bash
tool/release/build_android.sh prod
```

3. Run the `firebase crashlytics:symbols:upload` command it prints. Without it,
   crash reports of this version can't be read. Keep `build/symbols/` as well.
4. Upload `build/app/outputs/bundle/prodRelease/app-prod-release.aab` in the
   Play Console.

To try a release build on a phone, use `staging`: it makes an APK signed with
this computer's debug key, which is already registered in the staging project.

## 3. After the first upload (once)

In the Play Console, App integrity › App signing shows the **app signing key
certificate**. Its SHA-1 and SHA-256 are needed in two places:

1. Firebase console, prod project, Android app › Add fingerprint (both). Then
   download `google-services.json` into `android/app/src/prod/`. Google
   sign-in needs this.
2. The SHA-256 in `firebase/hosting/.well-known/assetlinks.json`, so that
   invite links open the app.

## 4. App Check

App Check tells Firebase that a request comes from the real app. The app sends
the proof already; **don't press Enforce yet**.

1. Firebase console › App Check › Apps: register the Android app with
   **Play Integrity** (it asks for the SHA-256 above).
2. For debug builds, the app prints a debug token in the phone's log (search
   for `DebugAppCheckProvider`). Add it under App Check › Apps › Manage debug
   tokens. Treat it like a password.
3. Watch App Check › APIs for a week or two. Enforce Firestore only when almost
   all requests are verified **and** the web app and the admin panel use App
   Check too: they don't yet, and enforcing would lock them out.

## Web app

```bash
tool/release/build_web.sh staging
```

makes `build/web-app-staging/` (`prod` likewise). Upload the whole folder to a
static host; nothing is uploaded by the script. What the host has to do:

- Serve it at the top of its own address. In a subfolder, give the folder as
  the second argument: `build_web.sh prod /deensathi/`.
- Answer unknown addresses such as `/quran/2` with the app. `404.html` does
  that on GitHub Pages. Cloudflare Pages does it by itself, but only without
  that file: delete `404.html` there.
- Leave the files as they are. A host that changes them (added statistics,
  "optimised" scripts) breaks the checksums and with them offline use.

In Firebase, add the address under Authentication › Settings › Authorised
domains, or Google sign-in won't work there.

Try a build in a normal browser window: load it, wait ten seconds, switch the
network off and open it again.
