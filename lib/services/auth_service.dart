import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e.code));
    } catch (e) {
      throw Exception("A mysterious force blocked your login attempt. Try again!");
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential credentialResult = await _firebaseAuth.signInWithCredential(credential);
      final user = credentialResult.user;
      if (user != null) {
        await FirestoreService().createUserProfile(
          user.uid,
          user.displayName ?? "Hero",
          user.email ?? "unknown@scroll.com"
        );
      }
      return credentialResult;
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e.code));
    } catch (e) {
      throw Exception("The Google scrying orb shattered! Try again.");
    }
  }

  Future<UserCredential?> registerWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential credentialResult = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credentialResult.user;
      if (user != null) {
        await FirestoreService().createUserProfile(
          user.uid,
          email.split('@')[0],
          email
        );
      }
      return credentialResult;
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e.code));
    } catch (e) {
      throw Exception("The archives failed to record your heroic name. Try again!");
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  String _handleAuthError(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return "Hero not found in the archives.";
      case 'wrong-password':
      case 'invalid-credential':
        return "Incorrect password! Your magic key failed.";
      case 'invalid-email':
        return "That scroll (email) appears to be forged.";
      case 'user-disabled':
        return "This hero has been banished from the realm.";
      case 'email-already-in-use':
        return "That email is already registered to another adventurer.";
      case 'weak-password':
        return "Your password shield is too weak! Try something stronger.";
      case 'too-many-requests':
        return "Too many failed spells! Rest at the inn and try again later.";
      default:
        return "An unknown magical anomaly occurred ($errorCode).";
    }
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
