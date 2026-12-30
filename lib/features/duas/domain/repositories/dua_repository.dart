import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';

abstract interface class DuaRepository {
  /// Every dua, in display order.
  Future<Result<List<Dua>>> allDuas();
}
