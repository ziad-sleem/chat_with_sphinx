import 'package:chat_with_sphinx/features/authentication/domain/models/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepo {
  Future<AppUser?> loginWithEmailAndPassword(String email, String password);
  Future<AppUser?> registerWithEmailAndPassword(
    String name,
    String email,
    String password,
  );
  Future<void> logout();
  Future<AppUser?> getCurrentUser();
  Future<String> sendPasswordAndResetEmail(String email);
  Future<void> deleteAccount();
  Future<AppUser?> signInWithGoogle();
  User? getCurrntUserInfo();
}
