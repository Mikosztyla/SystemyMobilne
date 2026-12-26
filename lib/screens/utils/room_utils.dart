String formatRooms(List<int> rooms, {bool short = false}) {
  if (rooms.isEmpty) return '';

  final sorted = [...rooms]..sort();
  final numbers = sorted.map((r) => r.toString()).toList();

  final start = short ? "" : "pok.";

  if (numbers.length == 1) return '$start ${numbers.first}';

  final allButLast = numbers.sublist(0, numbers.length - 1).join(', ');
  return '$start $allButLast i ${numbers.last}';
}

String floorName(int floor) {
  return switch (floor) {
    0 => "Parter",
    1 => "I piętro",
    2 => "II piętro",
    3 => "III piętro",
    4 => "IV piętro",
    _ => "Piętro poza skalą",
  };
}
