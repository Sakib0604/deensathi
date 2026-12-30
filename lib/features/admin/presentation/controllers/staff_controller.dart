import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who is signed in; invalidate it to check the role again.
final staffProvider = StreamProvider<Staff?>(
  (ref) => ref.watch(staffAuthRepositoryProvider).watch(),
  retry: (_, _) => null,
);
