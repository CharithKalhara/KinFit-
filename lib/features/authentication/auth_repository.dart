import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseSetupException implements Exception {
  const FirebaseSetupException();

  @override
  String toString() =>
      'Firebase is not configured for Kinfit yet. Add this project’s Firebase app configuration and try again.';
}

class AuthRepository {
  const AuthRepository();

  FirebaseAuth get _auth {
    if (Firebase.apps.isEmpty) throw const FirebaseSetupException();
    return FirebaseAuth.instance;
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw _message(error);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (error) {
      throw _message(error);
    }
  }

  Future<void> requestPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw _message(error);
    }
  }

  Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAuth.instance.signOut();
  }

  String _message(FirebaseAuthException error) => switch (error.code) {
    'email-already-in-use' =>
      'An account already uses this email. Try signing in instead.',
    'invalid-email' => 'Enter a valid email address.',
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'The email or password is incorrect.',
    'weak-password' => 'Choose a stronger password.',
    'too-many-requests' => 'Too many attempts. Wait a little and try again.',
    'network-request-failed' =>
      'Could not connect to Firebase. Check your connection and try again.',
    'operation-not-allowed' =>
      'Email and password sign-in is disabled in Firebase Authentication settings.',
    _ =>
      error.message ??
          'Firebase could not complete that request. Please try again.',
  };
}
