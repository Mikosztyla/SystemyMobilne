import "package:material_ui/material_ui.dart";

final _priceRegExp = RegExp(r"^\d+([.,]\d{1,2})?$");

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

FormFieldValidator<String> requiredField(String what) {
  return (value) {
    if (value == null || value.trim().isEmpty) return "Podaj $what";
    return null;
  };
}

String? validatePrice(String? value) {
  final text = value?.trim() ?? "";
  if (text.isEmpty) return "Wpisz cenę";
  if (!_priceRegExp.hasMatch(text)) return "Niepoprawna cena";

  final price = double.parse(text.replaceAll(",", "."));
  if (price <= 0) return "Cena musi być większa od zera";
  return null;
}

String? validateEnd(TimeOfDay start, TimeOfDay? end) {
  if (end == null) return null;

  final startMinutes = start.hour * 60 + start.minute;
  final endMinutes = end.hour * 60 + end.minute;
  if (endMinutes <= startMinutes) {
    return "Koniec musi być później niż początek";
  }
  return null;
}
