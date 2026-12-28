import 'package:firebase_auth/firebase_auth.dart';
import 'package:src/services/firebase_auth_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({
    this.allowOwnerSignIn = true,
  });

  final bool allowOwnerSignIn;

  bool isSignedIn = false;
  int signOutCalls = 0;
  int guestSignInCalls = 0;

  @override
  Future<void> signInOwner({
    required String email,
    required String password,
  }) async {
    if (!allowOwnerSignIn) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
      );
    }

    isSignedIn = true;
  }

  @override
  Future<void> signInGuest() async {
    guestSignInCalls++;
    isSignedIn = true;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    isSignedIn = false;
  }
}