import 'package:bursa_app/models/duty.dart';

class DutyException implements Exception {
  final String message;

  const DutyException(this.message);

  @override
  String toString() => message;
}

class DutyTakenException implements Exception {
  final Duty existing;
  const DutyTakenException(this.existing);
}