import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:safesound/models/app_user.dart';
import 'package:safesound/utils/constants.dart';
import 'dart:math';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Generate a 6-digit pairing code
  String _generatePairingCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  /// Sign up with email and password
  Future<AppUser?> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) return null;

      final pairingCode =
          role == UserRole.elder ? _generatePairingCode() : null;

      final user = AppUser(
        uid: credential.user!.uid,
        name: name,
        email: email,
        phone: phone,
        role: role,
        pairingCode: pairingCode,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toMap());

      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Sign in with email and password
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) return null;

      return await getUserData(credential.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Get user data from Firestore
  Future<AppUser?> getUserData(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();

    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!, uid);
  }

  /// Pair guardian with elder using pairing code
  Future<bool> pairWithElder(String guardianUid, String pairingCode) async {
    final query = await _firestore
        .collection(AppConstants.usersCollection)
        .where('pairingCode', isEqualTo: pairingCode)
        .where('role', isEqualTo: 'elder')
        .limit(1)
        .get();

    if (query.docs.isEmpty) return false;

    final elderDoc = query.docs.first;
    final elderUid = elderDoc.id;

    // Update both users
    final batch = _firestore.batch();
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(guardianUid),
      {'pairedWith': elderUid},
    );
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(elderUid),
      {'pairedWith': guardianUid},
    );

    // Create pairing record
    batch.set(
      _firestore.collection(AppConstants.pairingsCollection).doc(),
      {
        'guardianUid': guardianUid,
        'elderUid': elderUid,
        'pairedAt': DateTime.now().toIso8601String(),
        'active': true,
      },
    );

    await batch.commit();
    return true;
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email address.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}
