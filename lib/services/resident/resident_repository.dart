import 'dart:math';

import 'package:bursa_app/services/resident/resident_exception.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'package:bursa_app/firebase_options.dart';
import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/models/firestore_collections.dart';
import 'package:bursa_app/models/live_list.dart';

class ResidentRepository {
  final FirebaseFirestore _db;

  ResidentRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(FirestoreCollections.users);

  Future<FirebaseAuth> _secondaryAuth() async {
    const name = 'secondary';
    final existing = Firebase.apps.where((app) => app.name == name);
    final app = existing.isNotEmpty
        ? existing.first
        : await Firebase.initializeApp(
            name: name,
            options: DefaultFirebaseOptions.currentPlatform,
          );
    return FirebaseAuth.instanceFor(app: app);
  }

  String _randomPassword() {
    const chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#';
    final random = Random.secure();
    return List.generate(24, (_) => chars[random.nextInt(chars.length)]).join();
  }

  Future<void> addResident(AppUser user) async {
    final auth = await _secondaryAuth();

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: user.email,
        password: _randomPassword(),
      );

      try {
        await _users.doc(credential.user!.uid).set(user.toMap());
      } catch (_) {
        await credential.user!.delete();
        rethrow;
      }

      await auth.setLanguageCode('pl');
      await auth.sendPasswordResetEmail(email: user.email);
    } on FirebaseAuthException catch (e) {
      throw ResidentException(switch (e.code) {
        'email-already-in-use' => 'Konto z tym adresem już istnieje',
        'invalid-email' => 'Nieprawidłowy adres e-mail',
        'network-request-failed' => 'Brak połączenia z internetem',
        _ => 'Nie udało się dodać osoby. Spróbuj ponownie',
      });
    } on FirebaseException catch (e) {
      debugPrint("addResident: $e");
      throw const ResidentException(
        'Nie udało się zapisać danych. Spróbuj ponownie',
      );
    } finally {
      await auth.signOut();
    }
  }

  Future<void> updateResident(AppUser user) async {
    try {
      await _users.doc(user.id).update({
        UserFields.name: user.name,
        UserFields.surname: user.surname,
        UserFields.floor: user.floor,
        UserFields.roomNumber: user.roomNumber,
        UserFields.role: user.role.name,
      });
    } on FirebaseException catch (e) {
      debugPrint('updateResident: $e');
      throw const ResidentException(
        'Nie udało się zapisać zmian. Spróbuj ponownie',
      );
    }
  }

  Future<AppUser> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();

    if (data == null) {
      throw const ResidentException("Nie znaleziono danych użytkownika.");
    }
    return AppUser.fromMap(data, uid);
  }

  Stream<bool> watchUserExists(String uid) {
    return _users.doc(uid).snapshots().map((doc) => doc.exists);
  }

  Future<void> updateNotification(String uid, String field, bool value) async {
    try {
      await _users.doc(uid).update({field: value});
    } catch (e) {
      debugPrint("updateNotification: $e");
      throw const ResidentException("Nie udało się zapisać ustawienia.");
    }
  }

  Stream<LiveList<AppUser>> watchResidents() {
    return _users.snapshots(includeMetadataChanges: true).map((snapshot) {
      final users = <AppUser>[];
      for (final doc in snapshot.docs) {
        try {
          users.add(AppUser.fromMap(doc.data(), doc.id));
        } catch (e) {
          debugPrint("Pominięto mieszkankę ${doc.id} - złe dane $e");
        }
      }
      _sortUsers(users);
      return (items: users, fromCache: snapshot.metadata.isFromCache);
    });
  }

  void _sortUsers(List<AppUser> users) {
    users.sort((a, b) {
      final byFloor = a.floor.compareTo(b.floor);
      if (byFloor != 0) return byFloor;

      final byRoom = a.roomNumber.compareTo(b.roomNumber);
      if (byRoom != 0) return byRoom;

      final bySurname = a.surname.compareTo(b.surname);
      if (bySurname != 0) return bySurname;

      return a.name.compareTo(b.name);
    });
  }

  Future<void> deleteResident(AppUser user) async {
    try {
      await _users.doc(user.id).delete();
    } on FirebaseException catch (_) {
      debugPrint("deleteResident: $e");
      throw const ResidentException(
        "Nie udało się usunąć osoby. Spróbuj ponownie.",
      );
    }
  }
}
