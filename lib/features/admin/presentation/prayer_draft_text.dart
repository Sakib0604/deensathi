import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:intl/intl.dart';

/// Texts of the prayer-times pages (English only, like [AdminText]).
abstract final class PrayerDraftText {
  static const intro =
      'Minutes added to the calculated times, so they match the Islamic '
      'Foundation tables. Every change needs a second person.';
  static const neverPublished =
      'Nothing has been published from here yet. The app uses the calculated '
      'times.';
  static String live(DateTime at) => 'Live since ${AdminText.date(at)}.';
  static const goBack = 'Bring back the previous times';

  static const waitingTitle = 'Waiting for approval';
  static const waitingOwn =
      'Somebody else has to approve this: a reviewer or a second owner.';
  static const waitingReview =
      'Compare the changed districts with the official table before you '
      'approve.';
  static const approvedTitle = 'Approved';
  static const approvedBody =
      'The job publishes this at 8:37 PM Bangladesh time.';
  static const approvedSooner =
      'To publish sooner, open the publishing page and choose “Run workflow”.';
  static const publishNow = 'Open publishing page';
  static const publishingTitle = 'Publishing has started';
  static const publishingBody =
      "The job hasn't finished. It tries again on its next run. A new draft "
      'replaces this one.';
  static const rejectedTitle = 'The last draft was rejected';
  static const refusedTitle = 'The job refused the last draft';
  static const withdraw = 'Withdraw';
  static const approve = 'Approve';
  static const approveTitle = 'Approve these times?';
  static const approveBody =
      'People fast and pray by these times. Approve only what you compared '
      'with the official table.';
  static const reject = 'Reject';

  static const ramadanTitle = '1 Ramadan';
  static const ramadanBody =
      'Choose a date once the Islamic Foundation has announced it.';
  static const ramadanCalculated = 'Calculated by the app';
  static String ramadan(DateTime? start) =>
      start == null ? ramadanCalculated : day(start);
  static String ramadanChange(DateTime? from, DateTime? to) =>
      '$ramadanTitle: ${ramadan(from)} → ${ramadan(to)}';

  static const districts = 'Districts';
  static const search = 'Search a district';
  static const noOffsets = 'As calculated';
  static const changed = 'Changed';
  static const unknownDistrict = "This district isn't in the app.";

  static const dayBefore = 'Day before';
  static const dayAfter = 'Day after';
  static const earlier = 'One minute earlier';
  static const later = 'One minute later';
  static const bangladeshTime = 'Bangladesh time';
  static String calculated(DateTime at) => 'Calculated ${clock(at)}';
  static String wasLive(DateTime at) => 'Live now ${clock(at)}';

  static String day(DateTime d) => DateFormat('EEE d MMM y', 'en').format(d);
  static String clock(DateTime at) => TimeFormat.clock(at, bangla: false);

  static String prayer(Prayer p) => switch (p) {
    Prayer.fajr => 'Fajr (Sehri ends)',
    Prayer.sunrise => 'Sunrise',
    Prayer.dhuhr => 'Dhuhr',
    Prayer.asr => 'Asr',
    Prayer.maghrib => 'Maghrib (Iftar)',
    Prayer.isha => 'Isha',
  };
  static String _short(Prayer p) => prayer(p).split(' ').first;

  static String minutes(int n) => switch (n) {
    0 => '0',
    > 0 => '+$n',
    _ => '−${-n}',
  };

  static String offsets(Offsets? on) => on == null || on.isEmpty
      ? noOffsets
      : [
          for (final p in Prayer.values)
            if (on[p] case final n?) '${_short(p)} ${minutes(n)}',
        ].join(', ');

  static String changes(List<OffsetChange> changes) => [
    for (final c in changes)
      '${_short(c.prayer)} ${minutes(c.from)} → ${minutes(c.to)}',
  ].join(', ');

  static String districtCount(int n) =>
      n == 1 ? '1 district changes.' : '$n districts change.';
  static const submit = 'Send for approval';
  static const submitTitle = 'Send for approval?';
  static const discard = 'Discard';
}
