import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

DateTime startOfWeek(DateTime date){
  return DateTime(date.year, date.month, date.day - date.weekday + 1);
}

DateTime endOfWeek(DateTime date){
  return DateTime(date.year, date.month, date.day - date.weekday + 7, 23, 59);
}

bool isToday(DateTime date){
  final now = DateTime.now();
  return now.day == date.day && now.month == date.month && now.year == date.year;
}

DateTime addDays(DateTime date, int days){
  return DateTime(date.year, date.month, date.day + days, date.hour, date.minute);
}

DateTime startOfDay(DateTime date){
  return DateTime(date.year, date.month, date.day);
}

final timeFormat = DateFormat.Hm("pl");

DateTime combineDate(DateTime date, TimeOfDay time) =>
    DateTime(date.year, date.month, date.day, time.hour, time.minute);

String formatWeek(DateTime start, DateTime end) {
  if (start.month == end.month) {
    return start.day.toString() + DateFormat("-d MMMM", "pl").format(end);
  }
  return DateFormat("d MMMM", "pl").format(start) +
      DateFormat("-d MMMM", "pl").format(end);
}

String weekKey(DateTime date) =>
    DateFormat('yyyy-MM-dd').format(startOfWeek(date));

String formatTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';