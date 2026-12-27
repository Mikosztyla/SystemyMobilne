import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/models/duty.dart';
import 'package:bursa_app/theme/color_pair.dart';

class DutyColors extends ThemeExtension<DutyColors> {
  final ColorPair kitchen;
  final ColorPair bins;
  final ColorPair corridor;
  final ColorPair bathroom;
  final ColorPair cafe;
  final ColorPair green;
  final ColorPair study;

  const DutyColors({
    required this.kitchen,
    required this.bins,
    required this.corridor,
    required this.bathroom,
    required this.cafe,
    required this.green,
    required this.study,
  });

  static const light = DutyColors(
    kitchen: ColorPair(
      background: Color(0xFFFBE5BF),
      foreground: Color(0xFF845400),
    ),
    bins: ColorPair(
      background: Color(0xFFD9ECD3),
      foreground: Color(0xFF2F6427),
    ),
    corridor: ColorPair(
      background: Color(0xFFDCE6F7),
      foreground: Color(0xFF2B5C99),
    ),
    bathroom: ColorPair(
      background: Color(0xFFCDEDEC),
      foreground: Color(0xFF00676A),
    ),
    cafe: ColorPair(
      background: Color(0xFFF6DDE7),
      foreground: Color(0xFF8E3A5E),
    ),
    green: ColorPair(
      background: Color(0xFFE3EFC8),
      foreground: Color(0xFF4A6B12),
    ),
    study: ColorPair(
      background: Color(0xFFE7DEFF),
      foreground: Color(0xFF45387A),
    ),
  );

  ColorPair forType(DutyType type) => switch (type) {
    DutyType.kitchen => kitchen,
    DutyType.bins => bins,
    DutyType.corridor => corridor,
    DutyType.bathroom => bathroom,
    DutyType.cafe => cafe,
    DutyType.green => green,
    DutyType.study => study,
  };

  @override
  DutyColors copyWith({
    ColorPair? kitchen,
    ColorPair? bins,
    ColorPair? corridor,
    ColorPair? bathroom,
    ColorPair? cafe,
    ColorPair? green,
    ColorPair? study,
  }) {
    return DutyColors(
      kitchen: kitchen ?? this.kitchen,
      bins: bins ?? this.bins,
      corridor: corridor ?? this.corridor,
      bathroom: bathroom ?? this.bathroom,
      cafe: cafe ?? this.cafe,
      green: green ?? this.green,
      study: study ?? this.study,
    );
  }

  @override
  DutyColors lerp(DutyColors? other, double t) {
    if (other is! DutyColors) return this;
    return DutyColors(
      kitchen: ColorPair.lerp(kitchen, other.kitchen, t),
      bins: ColorPair.lerp(bins, other.bins, t),
      corridor: ColorPair.lerp(corridor, other.corridor, t),
      bathroom: ColorPair.lerp(bathroom, other.bathroom, t),
      cafe: ColorPair.lerp(cafe, other.cafe, t),
      green: ColorPair.lerp(green, other.green, t),
      study: ColorPair.lerp(study, other.study, t),
    );
  }
}
