import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';

abstract interface class TasbihRepository {
  /// Null when nothing has been counted yet.
  Result<TasbihState?> read();

  Future<Result<void>> save(TasbihState state);
}
