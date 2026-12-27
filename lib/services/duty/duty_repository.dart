import 'package:bursa_app/models/firestore_collections.dart';
import 'package:bursa_app/models/live_list.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:bursa_app/models/duty.dart';
import 'package:bursa_app/utils/date_utils.dart';
import 'package:bursa_app/services/duty/duty_exception.dart';

class DutyRepository {
  final FirebaseFirestore _db;

  DutyRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _duties =>
      _db.collection(FirestoreCollections.duties);

  Stream<LiveList<Duty>> watchWeek(DateTime weekStart, int floor) {
    return _duties
        .where(
          DutyFields.start,
          isEqualTo: weekKey(weekStart),
        )
        .where(DutyFields.floor, isEqualTo: floor)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          final duties = <Duty>[];
          for (final doc in snapshot.docs) {
            try {
              duties.add(Duty.fromMap(doc.data(), doc.id));
            } catch (e) {
              debugPrint("Pominięto dyżur ${doc.id} – złe dane: $e");
            }
          }
          duties.sort((a, b) => a.type.index.compareTo(b.type.index));
          return (items: duties, fromCache: snapshot.metadata.isFromCache);
        });
  }

  Future<void> assignDuty(Duty duty) async {
    final ref = _duties.doc(Duty.makeId(duty.start, duty.floor, duty.type));

    try {
      await _db.runTransaction((tx) async {
        final snapshot = await tx.get(ref);
        final data = snapshot.data();
        if (data != null) {
          throw DutyTakenException(Duty.fromMap(data, snapshot.id));
        }
        tx.set(ref, duty.toMap());
      });
    } on DutyTakenException {
      rethrow;
    } catch (e) {
      debugPrint('assignDuty: $e');
      throw const DutyException(
        'Nie udało się przydzielić dyżuru. Spróbuj ponownie.',
      );
    }
  }

  Future<void> updateDuty(Duty duty) async {
    try {
      await FirebaseFirestore.instance
          .collection(FirestoreCollections.duties)
          .doc(duty.id)
          .update({DutyFields.roomNumbers: duty.roomNumbers});
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw const DutyException('Błąd - ten przydział został usunięty.');
      }
      throw const DutyException(
        'Nie udało się zapisać zmian. Spróbuj ponownie.',
      );
    }
  }

  Future<void> deleteDuty(Duty duty) async {
    try {
      await _duties.doc(duty.id).delete();
    } catch (e) {
      throw const DutyException(
        'Nie udało się usunąć dyżuru. Spróbuj ponownie.',
      );
    }
  }
}
