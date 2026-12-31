import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum LookupState { idle, searching, invalid, notFound, offline, failed }

/// Finds one person or group. Nothing is searched while typing: every
/// search reads from the shared daily limit.
class LookupController extends Notifier<LookupState> {
  @override
  LookupState build() => LookupState.idle;

  void clear() {
    if (state != LookupState.searching) state = LookupState.idle;
  }

  Future<Subject?> find(String text) async {
    if (state == LookupState.searching) return null;
    final input = LookupInput.parse(text);
    if (input == null) {
      state = LookupState.invalid;
      return null;
    }
    state = LookupState.searching;
    final result = await ref.read(moderationRepositoryProvider).find(input);
    if (!ref.mounted) return null;
    return result.fold(
      onOk: (found) {
        state = found == null ? LookupState.notFound : LookupState.idle;
        return found;
      },
      onErr: (f) {
        state = f.type == FailureType.noInternet
            ? LookupState.offline
            : LookupState.failed;
        return null;
      },
    );
  }
}

final lookupControllerProvider =
    NotifierProvider.autoDispose<LookupController, LookupState>(
      LookupController.new,
    );
