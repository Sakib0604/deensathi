#!/bin/sh
# Tests the Firestore rules against the local emulator (nothing online):
# first the rules themselves, then the app's own writes, then the jobs.
# Needs Flutter, Node 22+, Java 17+ and the Firebase CLI; set FIREBASE to use
# another CLI. The full paths matter: the standalone Firebase CLI puts its
# own old Node first.
cd "$(dirname "$0")/../.." || exit 1
exec ${FIREBASE:-firebase} emulators:exec --only firestore \
  --project demo-deensathi "$(command -v node) --test firebase/test/rules.test.mjs \
  && $(command -v flutter) test --concurrency=1 \
  test/features/group_khatm/group_rules_emulator_test.dart \
  test/features/tracker/tracker_rules_emulator_test.dart \
  test/features/admin/moderation_rules_emulator_test.dart \
  test/features/admin/prayer_draft_rules_emulator_test.dart \
  test/features/admin/push_rules_emulator_test.dart \
  test/features/admin/banner_rules_emulator_test.dart \
  && jobs/gradlew -p jobs --console=plain test"
