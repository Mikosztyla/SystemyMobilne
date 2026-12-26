import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/utils/date_utils.dart';

class Duty {
  final String id;
  final List<int> roomNumbers;
  final int floor;
  final DateTime start;
  final DutyType type;

  const Duty({
    required this.id,
    required this.roomNumbers,
    required this.floor,
    required this.start,
    required this.type,
  });

  factory Duty.fromMap(Map<String, dynamic> data, String id) {
    return Duty(
      id: id,
      roomNumbers: List<int>.from(data[DutyFields.roomNumbers] as List? ?? []),
      floor: data[DutyFields.floor],
      start: DateTime.parse(data[DutyFields.start] as String),
      type:
          DutyType.values.asNameMap()[data[DutyFields.type]]!,
    );
  }

  Map<String, dynamic> toMap() => {
    DutyFields.roomNumbers: roomNumbers,
    DutyFields.floor: floor,
    DutyFields.start: weekKey(start),
    DutyFields.type: type.name,
  };

  static String makeId(DateTime weekStart, int floor, DutyType type) {
    return '${weekKey(weekStart)}_f${floor}_${type.name}';
  }

}

abstract final class DutyFields {
  static const roomNumbers = "roomNumbers";
  static const floor = "floor";
  static const start = "startAt";
  static const type = "type";
}

enum DutyType {
  kitchen('Kuchnia', Icons.kitchen_outlined, isMain: true),
  corridor('Korytarz', Icons.meeting_room_outlined, isMain: true),
  bins('Kosze', Icons.delete_outline_rounded, isMain: true),
  bathroom('Łazienka', Icons.bathtub_outlined),
  cafe('Kawiarenka', Icons.local_cafe_outlined),
  green('Zielony', Icons.local_florist_outlined),
  study('Uczelnia', Icons.school_outlined);

  const DutyType(this.label, this.icon, {this.isMain = false});

  final String label;
  final IconData icon;
  final bool isMain;

  static List<DutyType> get main => values.where((t) => t.isMain).toList();

  static List<DutyType> get other => values.where((t) => !t.isMain).toList();
}
