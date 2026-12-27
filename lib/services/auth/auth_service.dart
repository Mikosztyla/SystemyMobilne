import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:bursa_app/services/resident/resident_exception.dart';
import 'package:bursa_app/services/resident/resident_repository.dart';
import 'package:bursa_app/services/auth/auth_exception.dart';

class AuthService {
  final FirebaseAuth _auth;
  final ResidentRepository _residents;

  AuthService({FirebaseAuth? auth, ResidentRepository? residents})
    : _auth = auth ?? FirebaseAuth.instance,
      _residents = residents ?? ResidentRepository();

  String? get currentUid => _auth.currentUser?.uid;

  bool get isLoggedIn => _auth.currentUser != null;

  Future<bool> restoreSession() async {
    final user = await _auth.authStateChanges().first;
    return user != null;
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }

    try {
      await _residents.getUser(currentUid!);
    } on ResidentException {
      await _auth.signOut();
      throw const AuthException(
        "To konto nie ma dostępu do aplikacji. Skontaktuj się z administratorem.",
      );
    } catch (e) {
      debugPrint("signIn: $e");
      await _auth.signOut();
      throw const AuthException("Błąd bazy danych. Spróbuj ponownie");
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _messageFor(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Nieprawidłowy e-mail lub hasło',
    'invalid-email' => 'Nieprawidłowy adres e-mail',
    'too-many-requests' => 'Zbyt wiele prób. Spróbuj za chwilę',
    'network-request-failed' => 'Brak połączenia z internetem',
    _ => 'Błąd logowania ($code)',
  };
}
