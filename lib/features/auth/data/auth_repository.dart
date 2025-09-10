// =========================
// lib/features/auth/data/auth_repository.dart
// =========================
import 'dart:async';


/// Very tiny mock auth layer. Replace with Firebase/Auth0/etc.
class AuthRepository {
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (password != 'password123') {
      throw AuthException('Invalid credentials');
    }
  }


  Future<void> signUp({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
// accept anything as success for demo
  }
}


class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}