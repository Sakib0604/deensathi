import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';

/// The message on Home, for the owner only (the rules check).
abstract interface class BannerRepository {
  Future<Result<BannerBoard>> board();

  /// [HomeBanner.none] asks the job to take the message away.
  Future<Result<void>> queue(Staff by, HomeBanner banner);
  Future<Result<void>> withdraw(Staff by);
}
