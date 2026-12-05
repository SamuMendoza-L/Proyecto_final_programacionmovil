import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/flow_cash_user.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<FlowCashUser?> get userChanges =>
      _auth.userChanges().asyncMap((firebaseUser) async {
        if (firebaseUser == null) return null;
        final profileSnapshot = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();
        final profile = profileSnapshot.data();
        if (profile == null) return _userFromAuth(firebaseUser);
        return _userFromProfile(firebaseUser, profile);
      });

  @override
  Future<FlowCashUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw StateError('Firebase no devolvió un usuario después del ingreso.');
    }
    try {
      return await _readOrCreateProfile(firebaseUser);
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  @override
  Future<FlowCashUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw StateError('Firebase no devolvió un usuario después del registro.');
    }

    try {
      await firebaseUser.updateDisplayName(displayName.trim());
      return await _readOrCreateProfile(
        firebaseUser,
        preferredName: displayName.trim(),
      );
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Debes iniciar sesión para actualizar tu perfil.');
    }
    final name = displayName.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(displayName, 'displayName');
    }
    await user.updateDisplayName(name);
    await _firestore.collection('users').doc(user.uid).update({
      'displayName': name,
    });
  }

  @override
  Future<void> signOut() => _auth.signOut();

  Future<FlowCashUser> _readOrCreateProfile(
    User firebaseUser, {
    String? preferredName,
  }) async {
    final profileReference = _firestore
        .collection('users')
        .doc(firebaseUser.uid);
    var profileSnapshot = await profileReference.get();

    if (!profileSnapshot.exists) {
      final displayName =
          preferredName ??
          firebaseUser.displayName ??
          firebaseUser.email?.split('@').first ??
          'Usuario FlowCash';
      await profileReference.set({
        'uid': firebaseUser.uid,
        'email': firebaseUser.email ?? '',
        'displayName': displayName,
        'role': FlowCashRole.freelancer.firestoreValue,
        'createdAt': FieldValue.serverTimestamp(),
      });
      profileSnapshot = await profileReference.get();
    }

    final data = profileSnapshot.data();
    if (data == null) {
      throw StateError('No se pudo cargar el perfil de FlowCash.');
    }

    return _userFromProfile(firebaseUser, data);
  }

  FlowCashUser _userFromProfile(User firebaseUser, Map<String, dynamic> data) =>
      FlowCashUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: data['displayName'] as String? ?? 'Usuario FlowCash',
        role: FlowCashRoleLabel.fromFirestore(data['role'] as String?),
      );

  FlowCashUser _userFromAuth(User firebaseUser) => FlowCashUser(
    uid: firebaseUser.uid,
    email: firebaseUser.email ?? '',
    displayName:
        firebaseUser.displayName ??
        firebaseUser.email?.split('@').first ??
        'Usuario FlowCash',
    role: FlowCashRole.freelancer,
  );
}
