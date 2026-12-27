import 'package:bursa_app/utils/room_utils.dart';

class AppUser {
  final String name;
  final String surname;
  final int roomNumber;
  final int floor;
  final String email;
  final bool notifyDuties;
  final bool notifyLaundry;
  final UserRole role;
  final String id;

  const AppUser({
    required this.name,
    required this.surname,
    required this.roomNumber,
    required this.floor,
    required this.email,
    required this.notifyDuties,
    required this.notifyLaundry,
    required this.role,
    required this.id,
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String id) {
    return AppUser(
      name: data[UserFields.name] as String,
      surname: data[UserFields.surname] as String,
      roomNumber: data[UserFields.roomNumber] as int,
      floor: data[UserFields.floor] as int,
      email: data[UserFields.email] as String,
      role:
          UserRole.values.asNameMap()[data[UserFields.role]] ??
          UserRole.resident,
      notifyLaundry: data[UserFields.notifyLaundry] as bool? ?? true,
      notifyDuties: data[UserFields.notifyDuties] as bool? ?? true,
      id: id,
    );
  }

  Map<String, dynamic> toMap() => {
    UserFields.name: name,
    UserFields.surname: surname,
    UserFields.floor: floor,
    UserFields.email: email,
    UserFields.notifyDuties: notifyDuties,
    UserFields.notifyLaundry: notifyLaundry,
    UserFields.role: role.name,
    UserFields.roomNumber: roomNumber
  };

  bool get isAdmin => role == UserRole.admin;

  String get floorLabel => floorName(floor);

  String get initials {
    final first = name.isEmpty ? '' : name[0];
    final second = surname.isEmpty ? '' : surname[0];
    return (first + second).toUpperCase();
  }
}

abstract final class UserFields {
  static const name = "name";
  static const surname = "surname";
  static const email = "email";
  static const floor = "floor";
  static const roomNumber = "roomNumber";
  static const role = "role";
  static const notifyDuties = "notifyDuties";
  static const notifyLaundry = "notifyLaundry";
}

enum UserRole {
  admin("Administrator"),
  resident("Mieszkanka");

  const UserRole(this.label);

  final String label;
}
