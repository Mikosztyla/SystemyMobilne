final _lettersOnly = RegExp(r'^\p{L}+$', unicode: true);
final _lettersWithHyphen = RegExp(r'^\p{L}+(-\p{L}+)?$', unicode: true);

String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return "Podaj adres e-mail";
  }
  if (!value.contains("@")) {
    return "Nieprawidłowy adres e-mail";
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return "Podaj hasło";
  }
  return null;
}

String? validateName(String? value) {
  final name = value?.trim() ?? "";
  if (name.isEmpty) return "Podaj imię";
  if (!_lettersOnly.hasMatch(name)) return "Imię może zawierać tylko litery";
  return null;
}

String? validateSurname(String? value) {
  final surname = value?.trim() ?? "";
  if (surname.isEmpty) return "Podaj nazwisko";
  if (!_lettersWithHyphen.hasMatch(surname)) {
    return "Nazwisko może zawierać tylko litery oraz myślnik";
  }
  return null;
}

String? validateRoom(String? value) {
  final text = value?.trim() ?? "";
  if (text.isEmpty) return "Podaj numer pokoju";
  final room = int.tryParse(text);
  if (room == null) return "Podaj numer";
  return null;
}
