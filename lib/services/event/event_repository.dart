import 'package:bursa_app/models/event.dart';
import 'package:bursa_app/utils/date_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:bursa_app/models/firestore_collections.dart';
import 'package:bursa_app/models/live_list.dart';
import 'package:bursa_app/services/event/event_exception.dart';

class EventRepository {
  final FirebaseFirestore _db;

  EventRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection(FirestoreCollections.events);

  Stream<LiveList<Event>> watchUpcoming() {
    return _events
        .where(
          EventFields.start,
          isGreaterThanOrEqualTo: Timestamp.fromDate(
            startOfDay(DateTime.now()),
          ),
        )
        .orderBy(EventFields.start)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => _toEvents(snapshot));
  }

  Stream<LiveList<Event>> watchPast(int limit) {
    return _events
        .where(
          EventFields.start,
          isLessThan: Timestamp.fromDate(startOfDay(DateTime.now())),
        )
        .orderBy(EventFields.start, descending: true)
        .limit(limit)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => _toEvents(snapshot));
  }

  Stream<LiveList<Event>> watchWeek(DateTime weekStart) {
    return _events
        .where(
          EventFields.start,
          isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart),
        )
        .where(
          EventFields.start,
          isLessThan: Timestamp.fromDate(addDays(weekStart, 7)),
        )
        .orderBy(EventFields.start)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => _toEvents(snapshot));
  }

  Future<void> addEvent(Event event) async {
    final eventRef = _events.doc();
    try {
      await eventRef.set(event.toMap());
    } on FirebaseException catch (e) {
      debugPrint("addEvent: $e");
      throw const EventException(
        "Nie udało się dodać wydarzenia. Spróbuj ponownie",
      );
    }
  }

  Future<void> updateEvent(Event event) async {
    try {
      await _events.doc(event.id).update({
        EventFields.title: event.title,
        EventFields.place: event.place,
        EventFields.start: Timestamp.fromDate(event.start),
        EventFields.end: event.end == null
            ? null
            : Timestamp.fromDate(event.end!),
        EventFields.description: event.description,
        EventFields.type: event.type.name,
        EventFields.organizer: event.organizer,
      });
    } on FirebaseException catch (e) {
      debugPrint("updateEvent: $e");
      throw const EventException(
        "Nie udało się zapisać zmian. Spróbuj ponownie",
      );
    }
  }

  Future<void> deleteEvent(Event event) async {
    try {
      await _events.doc(event.id).delete();
    } on FirebaseException catch (e) {
      debugPrint("deleteEvent: $e");
      throw const EventException(
        "Nie udało się usunąć wydarzenia. Spróbuj ponownie.",
      );
    }
  }

  LiveList<Event> _toEvents(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final events = <Event>[];
    for (final doc in snapshot.docs) {
      try {
        events.add(Event.fromMap(doc.data(), doc.id));
      } catch (e) {
        debugPrint('Pominięto wydarzenie ${doc.id} – złe dane: $e');
      }
    }
    return (items: events, fromCache: snapshot.metadata.isFromCache);
  }
}
