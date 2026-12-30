import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';

/// Prayer-time drafts, for the owner and reviewers (the rules check).
abstract interface class PrayerDraftRepository {
  Future<Result<PrayerBoard>> board();

  /// Puts [values] up for approval; replaces an earlier draft.
  Future<Result<void>> submit(Staff by, PrayerValues values);
  Future<Result<void>> withdraw(Staff by, PrayerDraft draft);

  /// Refused when [draft] was replaced since it was read.
  Future<Result<void>> decide(
    Staff by,
    PrayerDraft draft, {
    required bool approved,
  });
}
