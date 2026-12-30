import 'package:deensathi/core/auth/auth_repository.dart';
import 'package:deensathi/core/auth/firebase_auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const FirebaseAuthRepository(),
);
