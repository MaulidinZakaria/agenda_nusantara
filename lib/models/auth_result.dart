// lib/models/auth_result.dart

import 'user.dart';

class AuthResult {
  final User? user;
  final String? error;

  const AuthResult({
    this.user,
    this.error,
  });

  bool get isSuccess => user != null;
}
