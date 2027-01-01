import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Authentication contract used by the application.
abstract interface class AuthService {
  Future<void> signInOwner({required String email, required String password});

  Future<void> signInGuest();

  Future<void> signOut();
}

/// Thrown when the authenticated user is not a bakery owner.
class OwnerAccessDeniedException implements Exception {}

/// Thrown when the application cannot verify the user's owner role.
class OwnerRoleVerificationException implements Exception {}

/// Firebase Authentication and owner-role verification.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  Future<void> signInOwner({
    required String email,
    required String password,
  }) async {
    // 1. Authenticate the user.
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      await _signOutAfterFailedAuthorization();
      throw OwnerRoleVerificationException();
    }

    // 2. Retrieve the user's document from Firestore.
    DocumentSnapshot<Map<String, dynamic>> userDocument;

    try {
      userDocument = await _firestore.collection('users').doc(user.uid).get();
    } catch (_) {
      await _signOutAfterFailedAuthorization();
      throw OwnerRoleVerificationException();
    }

    // 3. Check the user's role.
    final role = userDocument.data()?['role'];

    if (!userDocument.exists || role != 'owner') {
      await _signOutAfterFailedAuthorization();
      throw OwnerAccessDeniedException();
    }

    // Only users with the owner role can proceed.
  }

  Future<void> _signOutAfterFailedAuthorization() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Preserve the original authorization error.
    }
  }

  @override
  Future<void> signInGuest() async {
    // Reuse the existing anonymous session if available.
    if (_auth.currentUser?.isAnonymous == true) {
      return;
    }

    // Sign out an existing non-anonymous user first.
    if (_auth.currentUser != null) {
      await _auth.signOut();
    }

    // Create a new anonymous customer session.
    await _auth.signInAnonymously();
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
