/// One change to a document. Values may be plain data (strings, numbers,
/// booleans, [DateTime]s, lists, maps) or a [FieldChange].
sealed class DocWrite {
  const DocWrite(this.path);

  final String path;
}

/// Creates the document; the security rules refuse it if it exists.
class DocCreate extends DocWrite {
  const DocCreate(super.path, this.data);

  final Map<String, Object?> data;
}

/// Changes some fields of an existing document. Keys are dotted paths, such
/// as `juz.7`.
class DocUpdate extends DocWrite {
  const DocUpdate(super.path, this.changes);

  final Map<String, Object?> changes;
}

/// Like [DocUpdate], but creates the document if there is none. For data two
/// phones may write at the same moment: neither can wipe the other's fields.
class DocMerge extends DocWrite {
  const DocMerge(super.path, this.changes);

  final Map<String, Object?> changes;
}

class DocDelete extends DocWrite {
  const DocDelete(super.path);
}

/// Values the server works out.
sealed class FieldChange {
  const FieldChange();
}

class ServerTime extends FieldChange {
  const ServerTime();
}

class RemoveField extends FieldChange {
  const RemoveField();
}

class Increment extends FieldChange {
  const Increment(this.by);

  final int by;
}

class AddToList extends FieldChange {
  const AddToList(this.value);

  final String value;
}

class RemoveFromList extends FieldChange {
  const RemoveFromList(this.value);

  final String value;
}

typedef StoredDoc = ({String id, Map<String, Object?> data});

/// The few Firestore operations repositories use, behind an interface so
/// their writes can be tested against the security rules in the emulator.
/// Methods throw an `AppFailure`; repositories turn it into a `Result`.
abstract interface class DocumentStore {
  /// The document, or null if there is none. Uses the copy on the phone when
  /// the server can't be reached.
  Future<Map<String, Object?>?> get(String path);

  /// The document now and after every change.
  Stream<Map<String, Object?>?> watch(String path);

  /// Documents of a collection, from the server only. [where] keeps those
  /// whose field equals the value; [newestBy] sorts by a time, newest first.
  /// Using both would need an index in Firestore.
  Future<List<StoredDoc>> list(
    String collection, {
    (String, Object)? where,
    String? newestBy,
    int limit = 100,
  });

  /// All of [writes] or none. Fails at once when offline, instead of
  /// waiting in a queue and being refused later.
  Future<void> commit(List<DocWrite> writes);
}
