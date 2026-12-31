import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/banners/domain/entities/banner_rules.dart';

abstract interface class BannerRepository {
  Result<BannerDismissals> read();

  Future<Result<void>> save(BannerDismissals dismissals);
}
