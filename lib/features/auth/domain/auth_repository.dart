import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Stream<User?> get authStateChanges;
  Future<User?> signIn({required String email, required String password});
  Future<User?> signUp({required String email, required String password, required String displayName});
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
  Future<void> updateDisplayName(String name);
}
