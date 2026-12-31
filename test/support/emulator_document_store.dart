import 'dart:convert';
import 'dart:io';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/firestore/document_store.dart';

/// Talks to the local Firestore emulator as [uid] (null = skip the rules,
/// like the Admin SDK), so the app's writes meet the real security rules.
class EmulatorDocumentStore implements DocumentStore {
  const EmulatorDocumentStore(this.uid) : role = null;

  /// Signed in to the admin panel with Google.
  const EmulatorDocumentStore.staff(this.uid, this.role);

  static final String? host = Platform.environment['FIRESTORE_EMULATOR_HOST'];
  static const String _project = 'demo-deensathi';
  static const String _root =
      'projects/$_project/databases/(default)/documents';

  final String? uid;
  final String? role;

  static Future<void> clear() async {
    await _send('DELETE', 'emulator/v1/$_root', 'Bearer owner');
  }

  String get _auth {
    if (uid == null) return 'Bearer owner';
    String part(Object json) =>
        base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final claims = {
      'iss': 'https://securetoken.google.com/$_project',
      'aud': _project,
      'sub': uid,
      'user_id': uid,
      'iat': now,
      'exp': now + 3600,
      'firebase': {
        'sign_in_provider': role == null ? 'anonymous' : 'google.com',
        'identities': const <String, Object?>{},
      },
      'role': ?role,
    };
    // Unsigned: only the emulator accepts it.
    return 'Bearer ${part({'alg': 'none'})}.${part(claims)}.';
  }

  static Future<(int, String)> _send(
    String method,
    String path,
    String auth, [
    Object? body,
  ]) async {
    final client = HttpClient();
    try {
      final request = await client.openUrl(
        method,
        Uri.parse('http://$host/$path'),
      );
      request.headers
        ..set('authorization', auth)
        ..contentType = ContentType.json;
      if (body != null) request.write(jsonEncode(body));
      final response = await request.close();
      return (response.statusCode, await utf8.decodeStream(response));
    } finally {
      client.close();
    }
  }

  static AppFailure _failure(int status, String body) =>
      AppFailure(switch (status) {
        403 => FailureType.forbidden,
        404 => FailureType.notFound,
        409 => FailureType.conflict,
        _ => FailureType.unknown,
      }, message: body);

  @override
  Future<Map<String, Object?>?> get(String path) async {
    final (status, body) = await _send('GET', 'v1/$_root/$path', _auth);
    if (status == 404) return null;
    if (status != 200) throw _failure(status, body);
    final doc = jsonDecode(body) as Map<String, dynamic>;
    return _decodeFields(doc['fields']);
  }

  @override
  Future<List<StoredDoc>> list(
    String collection, {
    (String, Object)? where,
    String? newestBy,
    int limit = 100,
  }) async {
    final parts = collection.split('/');
    final parent = [_root, ...parts.take(parts.length - 1)].join('/');
    final (status, body) = await _send('POST', 'v1/$parent:runQuery', _auth, {
      'structuredQuery': {
        'from': [
          {'collectionId': parts.last},
        ],
        if (where case (final field, final value))
          'where': {
            'fieldFilter': {
              'field': {'fieldPath': field},
              'op': 'EQUAL',
              'value': _encode(value),
            },
          },
        if (newestBy != null)
          'orderBy': [
            {
              'field': {'fieldPath': newestBy},
              'direction': 'DESCENDING',
            },
          ],
        'limit': limit,
      },
    });
    if (status != 200) throw _failure(status, body);
    return [
      for (final row in jsonDecode(body) as List<dynamic>)
        if ((row as Map<String, dynamic>)['document']
            case final Map<String, dynamic> doc)
          (
            id: (doc['name'] as String).split('/').last,
            data: _decodeFields(doc['fields']),
          ),
    ];
  }

  @override
  Stream<Map<String, Object?>?> watch(String path) =>
      Stream.fromFuture(get(path));

  @override
  Future<void> commit(List<DocWrite> writes) async {
    final (status, body) = await _send('POST', 'v1/$_root:commit', _auth, {
      'writes': [for (final w in writes) _write(w)],
    });
    if (status != 200) throw _failure(status, body);
  }

  static Map<String, Object?> _write(DocWrite w) {
    final name = '$_root/${w.path}';
    if (w is DocDelete) return {'delete': name};
    final (data, isUpdate) = switch (w) {
      DocCreate(:final data) => (data, false),
      DocUpdate(:final changes) || DocMerge(:final changes) => (changes, true),
      DocDelete() => throw StateError('handled above'),
    };
    final plain = <String, Object?>{};
    final mask = <String>[];
    final transforms = <Map<String, Object?>>[];

    // Puts [value] at [path], turning server-side values into transforms.
    void place(List<String> path, Object? value, {required bool masked}) {
      final field = path.map((p) => '`$p`').join('.');
      final transform = switch (value) {
        ServerTime() => {'setToServerValue': 'REQUEST_TIME'},
        Increment(:final by) => {'increment': _encode(by)},
        AddToList(:final value) => {
          'appendMissingElements': {
            'values': [_encode(value)],
          },
        },
        RemoveFromList(:final value) => {
          'removeAllFromArray': {
            'values': [_encode(value)],
          },
        },
        _ => null,
      };
      if (transform != null) {
        transforms.add({'fieldPath': field, ...transform});
        return;
      }
      if (masked) mask.add(field);
      if (value is RemoveField) return;
      var node = plain;
      for (final p in path.take(path.length - 1)) {
        node = (node[p] ??= <String, Object?>{}) as Map<String, Object?>;
      }
      if (value is Map) {
        node[path.last] ??= <String, Object?>{};
        for (final e in value.entries) {
          place([...path, '${e.key}'], e.value, masked: false);
        }
      } else {
        node[path.last] = value;
      }
    }

    for (final e in data.entries) {
      place(isUpdate ? e.key.split('.') : [e.key], e.value, masked: isUpdate);
    }
    return {
      'update': {'name': name, 'fields': _encodeFields(plain)},
      if (isUpdate) 'updateMask': {'fieldPaths': mask},
      if (w is DocUpdate) 'currentDocument': {'exists': true},
      'updateTransforms': transforms,
    };
  }

  static Map<String, Object?> _encodeFields(Map<Object?, Object?> map) => {
    for (final e in map.entries) '${e.key}': _encode(e.value),
  };

  static Map<String, Object?> _encode(Object? v) => switch (v) {
    null => {'nullValue': null},
    bool() => {'booleanValue': v},
    int() => {'integerValue': '$v'},
    String() => {'stringValue': v},
    DateTime() => {'timestampValue': v.toUtc().toIso8601String()},
    List() => {
      'arrayValue': {'values': v.map(_encode).toList()},
    },
    Map() => {
      'mapValue': {'fields': _encodeFields(v)},
    },
    _ => throw ArgumentError('Not a Firestore value: $v'),
  };

  static Map<String, Object?> _decodeFields(Object? fields) => {
    if (fields is Map<String, dynamic>)
      for (final e in fields.entries)
        e.key: _decode(e.value as Map<String, dynamic>),
  };

  static Object? _decode(Map<String, dynamic> v) => switch (v) {
    {'integerValue': final String n} => int.parse(n),
    {'timestampValue': final String t} => DateTime.parse(t),
    {'arrayValue': final Map<String, dynamic> a} => [
      for (final e in (a['values'] as List<dynamic>? ?? const []))
        _decode(e as Map<String, dynamic>),
    ],
    {'mapValue': final Map<String, dynamic> m} => _decodeFields(m['fields']),
    _ => v.values.first,
  };
}
