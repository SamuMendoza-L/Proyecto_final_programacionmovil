import '../entities/flow_cash_user.dart';

abstract interface class AuthRepository {
  Stream<FlowCashUser?> get userChanges;

  Future<FlowCashUser> signIn({
    required String email,
    required String password,
  });

  Future<FlowCashUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> updateDisplayName(String displayName);

  Future<void> signOut();
}
