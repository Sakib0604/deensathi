import 'package:deensathi/core/error/result.dart';

/// The people whose names this user doesn't want to see. Kept on this phone
/// only: nobody else can tell, and it applies in every group.
abstract interface class HiddenMembersRepository {
  Result<Set<String>> read();
  Future<Result<void>> save(Set<String> uids);
}
