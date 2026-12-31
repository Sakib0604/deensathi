import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/data/audit_writes.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/banner_repository.dart';

/// The same documents as `jobs/` (PublishBanner.java).
class FirestoreBannerRepository implements BannerRepository {
  const FirestoreBannerRepository(this._store);

  final DocumentStore _store;

  static const String _request = 'admin/banner';
  static const String _live = 'admin/bannerLive';
  static const String _target = 'banner';

  @override
  Future<Result<BannerBoard>> board() async {
    try {
      final [request, live] = await Future.wait([
        _store.get(_request),
        _store.get(_live),
      ]);
      return Ok(
        BannerBoard(live: _banner(live), request: _readRequest(request)),
      );
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  static HomeBanner _banner(Map<String, Object?>? d) => switch (d) {
    {
      'bn': final String bn,
      'en': final String en,
      'until': final String until,
    } =>
      HomeBanner(bn: bn, en: en, until: DateTime.tryParse(until)),
    _ => HomeBanner.none,
  };

  static BannerRequest? _readRequest(Map<String, Object?>? d) {
    if (d case {'state': final String state, 'at': final DateTime at}) {
      final known = RequestState.values.asNameMap()[state];
      if (known == null) return null;
      return BannerRequest(
        banner: _banner(d),
        state: known,
        at: at,
        refusal: d['refusal'] is String ? d['refusal']! as String : null,
      );
    }
    return null;
  }

  @override
  Future<Result<void>> queue(Staff by, HomeBanner banner) => _commit([
    DocCreate(_request, {
      'bn': banner.bn.trim(),
      'en': banner.en.trim(),
      'until': switch (banner.until) {
        final until? => until.toIso8601String().substring(0, 10),
        null => '',
      },
      'state': RequestState.queued.name,
      'byUid': by.uid,
      'at': const ServerTime(),
    }),
    ...AuditWrites.of(by, AuditAction.requestBanner, _target),
  ]);

  @override
  Future<Result<void>> withdraw(Staff by) => _commit([
    DocUpdate(_request, {'state': RequestState.withdrawn.name}),
    ...AuditWrites.of(by, AuditAction.withdrawBanner, _target),
  ]);

  Future<Result<void>> _commit(List<DocWrite> writes) async {
    try {
      await _store.commit(writes);
      return const Ok(null);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
