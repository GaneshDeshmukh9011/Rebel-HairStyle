import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authChanges() => _auth.authStateChanges();

  Future<void> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();

  Future<bool> isPlatformAdmin(String uid) async {
    final doc = await _db.collection('platform_admins').doc(uid).get();
    return doc.exists;
  }

  Stream<AppUser?> watchProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (doc) => doc.exists ? AppUser.fromDoc(doc) : null,
        );
  }

  /// Creates the login, the salon (with a 14-day trial) and the owner profile.
  Future<void> registerOwner({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String salonName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    final user = cred.user!;
    try {
      final salonRef = _db.collection('salons').doc();
      final batch = _db.batch();
      batch.set(salonRef, {
        'name': salonName.trim(),
        'ownerId': user.uid,
        'ownerName': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'status': 'trial',
        'plan': 'trial',
        'trialEndsAt': Timestamp.fromDate(
            DateTime.now().add(const Duration(days: kTrialDays))),
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.set(_db.collection('users').doc(user.uid), {
        'role': AppRoles.owner,
        'salonId': salonRef.id,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (e) {
      await user.delete(); // don't leave a half-created account behind
      rethrow;
    }
  }

  Future<void> registerCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    final user = cred.user!;
    try {
      await _db.collection('users').doc(user.uid).set({
        'role': AppRoles.customer,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      await user.delete();
      rethrow;
    }
  }
}
