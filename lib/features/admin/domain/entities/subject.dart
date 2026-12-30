import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';

/// Somebody or something the panel has a page about.
sealed class Subject {
  const Subject(this.id);

  final String id;

  @override
  bool operator ==(Object other) =>
      other is Subject && other.runtimeType == runtimeType && other.id == id;

  @override
  int get hashCode => Object.hash(runtimeType, id);
}

final class PersonSubject extends Subject {
  const PersonSubject(super.id);
}

final class GroupSubject extends Subject {
  const GroupSubject(super.id);
}

/// What staff typed to find somebody. Never a name: names aren't unique,
/// and searching them would mean reading everybody's.
class LookupInput {
  const LookupInput._({this.inviteCode, this.id});

  static final RegExp _id = RegExp(r'^[A-Za-z0-9]{1,128}$');

  /// Null when it can be neither an invite nor an id.
  static LookupInput? parse(String text) {
    final code = GroupInput.inviteCodeIn(text);
    if (code != null) return LookupInput._(inviteCode: code);
    final id = text.trim();
    return _id.hasMatch(id) ? LookupInput._(id: id) : null;
  }

  final String? inviteCode;

  /// Of a person or a group.
  final String? id;
}
