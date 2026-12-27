import 'package:intl/intl.dart';

String peopleCount(int n) => Intl.plural(
  n,
  one: '$n osoba',
  few: '$n osoby',
  many: '$n osób',
  other: '$n osoby',
  locale: 'pl',
);