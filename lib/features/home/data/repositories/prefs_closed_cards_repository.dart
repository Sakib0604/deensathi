import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/home/domain/repositories/closed_cards_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsClosedCardsRepository implements ClosedCardsRepository {
  const PrefsClosedCardsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _announcement = 'home.closed_announcement';
  static const String _installHint = 'home.closed_install_hint';
  static const Set<String> keys = {_announcement, _installHint};

  static String _key(HomeCard card) => switch (card) {
    HomeCard.announcement => _announcement,
    HomeCard.installHint => _installHint,
  };

  @override
  Result<String?> read(HomeCard card) {
    try {
      return Ok(_prefs.getString(_key(card)));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Closed read: $e'));
    }
  }

  @override
  Future<Result<void>> save(HomeCard card, String id) async {
    try {
      await _prefs.setString(_key(card), id);
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Closed save: $e'));
    }
  }
}
