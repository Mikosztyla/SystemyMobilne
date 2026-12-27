import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/models/current_session.dart';
import 'package:bursa_app/models/event.dart';
import 'package:bursa_app/models/firestore_collections.dart';
import 'package:bursa_app/models/laundry_session.dart';
import 'package:bursa_app/models/live_list.dart';
import 'package:bursa_app/models/machine.dart';
import 'package:bursa_app/services/laundry/laundry_exception.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

typedef FeeCollection = ({DateTime start, DateTime? end});

typedef LaundryUserSettings = ({String name, bool notifyLaundry});

class LaundryRepository {
  final FirebaseFirestore _db;

  LaundryRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _machines =>
      _db.collection(FirestoreCollections.machines);

  CollectionReference<Map<String, dynamic>> get _sessions =>
      _db.collection(FirestoreCollections.laundrySessions);

  Stream<LiveList<Machine>> watchMachines() {
    return _machines.snapshots(includeMetadataChanges: true).map((snapshot) {
      final machines = <Machine>[];
      for (final doc in snapshot.docs) {
        try {
          machines.add(Machine.fromMap(doc.id, doc.data()));
        } catch (e) {
          debugPrint("Pominięto urządzenie ${doc.id} – złe dane: $e");
        }
      }
      machines.sort((a, b) => a.name.compareTo(b.name));
      return (items: machines, fromCache: snapshot.metadata.isFromCache);
    });
  }

  Stream<List<LaundrySession>> watchSessionsOf(String uid) {
    return _sessions
        .where(LaundrySessionFields.userId, isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          final sessions = <LaundrySession>[];
          for (final doc in snapshot.docs) {
            try {
              sessions.add(LaundrySession.fromMap(doc.id, doc.data()));
            } catch (e) {
              debugPrint("Pominięto pranie ${doc.id} – złe dane: $e");
            }
          }
          sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
          return sessions;
        });
  }

  Stream<FeeCollection?> watchNextFeeCollection() {
    return _db
        .collection(FirestoreCollections.events)
        .where("type", isEqualTo: EventType.payment.name)
        .snapshots()
        .map((snapshot) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          FeeCollection? next;
          for (final doc in snapshot.docs) {
            final start = (doc.data()[EventFields.start] as Timestamp?)?.toDate();
            if (start == null || start.isBefore(today)) continue;
            if (next == null || start.isBefore(next.start)) {
              next = (
                start: start,
                end: (doc.data()[EventFields.end] as Timestamp?)?.toDate(),
              );
            }
          }
          return next;
        });
  }

  Stream<LaundryUserSettings> watchUserSettings(String uid) {
    return _db.collection(FirestoreCollections.users).doc(uid).snapshots().map((
      snapshot,
    ) {
      final data = snapshot.data();
      final name = [
        data?[UserFields.name],
        data?[UserFields.surname],
      ].whereType<String>().where((part) => part.isNotEmpty).join(" ");
      return (
        name: name,
        notifyLaundry: data?[UserFields.notifyLaundry] as bool? ?? true,
      );
    });
  }

  Future<void> startWash({
    required Machine machine,
    required String userId,
    required String userName,
    required int durationMinutes,
    required bool replaceRunning,
  }) async {
    final machineRef = _machines.doc(machine.id);
    final sessionRef = _sessions.doc();

    try {
      await _db.runTransaction((tx) async {
        final snapshot = await tx.get(machineRef);
        final data = snapshot.data();
        if (data == null) {
          throw const LaundryException("Tego urządzenia nie ma już w systemie.");
        }
        final fresh = Machine.fromMap(snapshot.id, data);
        final startedAt = DateTime.now();
        if (fresh.outOfOrder) {
          throw const LaundryException("To urządzenie ma awarię.");
        }
        if (fresh.isBusyAt(startedAt) && !replaceRunning) {
          throw const LaundryException(
            "Ktoś właśnie uruchomił to urządzenie.",
          );
        }

        final session = LaundrySession(
          id: sessionRef.id,
          machineId: fresh.id,
          machineName: fresh.name,
          userId: userId,
          userName: userName,
          startedAt: startedAt,
          durationMinutes: durationMinutes,
          costGrosze: fresh.priceGrosze,
        );
        final current = CurrentSession(
          sessionId: sessionRef.id,
          userId: userId,
          userName: userName,
          startedAt: startedAt,
          durationMinutes: durationMinutes,
        );

        tx.set(sessionRef, session.toMap());
        tx.update(machineRef, {MachineFields.currentSession: current.toMap()});
      });
    } on LaundryException {
      rethrow;
    } catch (e) {
      debugPrint("startWash: $e");
      throw const LaundryException(
        "Nie udało się rozpocząć prania. Sprawdź internet i spróbuj ponownie.",
      );
    }
  }

  Future<void> finishWash({
    required Machine machine,
    required String userId,
    DateTime? finishedAt,
  }) async {
    final machineRef = _machines.doc(machine.id);
    final expectedSessionId = machine.currentSession?.sessionId;

    try {
      await _db.runTransaction((tx) async {
        final snapshot = await tx.get(machineRef);
        final data = snapshot.data();
        if (data == null) return;
        final current = Machine.fromMap(snapshot.id, data).currentSession;
        if (current == null || current.userId != userId) return;
        if (current.sessionId != expectedSessionId) return;

        tx.update(_sessions.doc(current.sessionId), {
          LaundrySessionFields.finishedAt: finishedAt == null
              ? Timestamp.now()
              : Timestamp.fromDate(finishedAt),
        });
        tx.update(machineRef, {MachineFields.currentSession: null});
      });
    } catch (e) {
      debugPrint("finishWash: $e");
      throw const LaundryException(
        "Nie udało się zakończyć prania. Spróbuj ponownie.",
      );
    }
  }

  Future<bool> _qrCodeTaken(String code, {String? exceptId}) async {
    final result = await _machines
        .where(MachineFields.qrCode, isEqualTo: code)
        .get();
    return result.docs.any((doc) => doc.id != exceptId);
  }

  Future<void> addMachine(Machine machine) async {
    if (await _qrCodeTaken(machine.qrCode, exceptId: machine.id)) {
      throw const LaundryException('Ten kod QR ma już inne urządzenie.');
    }

    final machineRef = _machines.doc();
    try {
      await machineRef.set(machine.toMap());
    } on FirebaseException catch (_) {
      throw const LaundryException(
        "Nie udało się dodać urządzenia. Spróbuj ponownie.",
      );
    }
  }

  Future<void> updateMachine(Machine machine) async {
    if (await _qrCodeTaken(machine.qrCode, exceptId: machine.id)) {
      throw const LaundryException('Ten kod QR ma już inne urządzenie.');
    }

    try {
      await FirebaseFirestore.instance
          .collection(FirestoreCollections.machines)
          .doc(machine.id)
          .update({
            MachineFields.name: machine.name,
            MachineFields.outOfOrder: machine.outOfOrder,
            MachineFields.place: machine.place,
            MachineFields.priceGrosze: machine.priceGrosze,
            MachineFields.qrCode: machine.qrCode,
          });
    } on FirebaseException catch (_) {
      throw const LaundryException(
        "Nie udało się zapisać zmian. Spróbuj ponownie.",
      );
    }
  }

  Future<void> deleteMachine(Machine machine) async {
    final machineRef = _machines.doc(machine.id);

    try {
      await _db.runTransaction((tx) async {
        final snapshot = await tx.get(machineRef);
        final data = snapshot.data();
        if (data == null) return;

        final fresh = Machine.fromMap(snapshot.id, data);
        if (fresh.isBusyAt(DateTime.now())) {
          throw const LaundryException(
            "Na tym urządzeniu trwa program. Usuń je, gdy się skończy.",
          );
        }

        tx.delete(machineRef);
      });
    } on LaundryException {
      rethrow;
    } catch (e) {
      throw const LaundryException(
        "Nie udało się usunąć urządzenia. Spróbuj ponownie.",
      );
    }
  }
}
