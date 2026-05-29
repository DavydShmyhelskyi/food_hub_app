import 'package:firebase_auth/firebase_auth.dart';
import '../data/auth_data_source.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Stream<User?> get authStateChanges => _dataSource.authStateChanges;

  @override
  Future<User?> signIn({required String email, required String password}) =>
      _dataSource.signIn(email, password);

  @override
  Future<User?> signUp({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _dataSource.signUp(email, password, displayName);

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<void> sendPasswordReset(String email) =>
      _dataSource.sendPasswordReset(email);

  @override
  Future<void> updateDisplayName(String name) =>
      _dataSource.updateDisplayName(name);
}
