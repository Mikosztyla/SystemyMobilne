import 'package:bursa_app/theme/admin_colors.dart';
import 'package:bursa_app/theme/duty_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/theme/status_colors.dart';

import 'package:bursa_app/theme/event_colors.dart';

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5B4B8A),
      brightness: Brightness.light,
      surface: const Color(0xFFFCF8F3),
      primaryContainer: const Color(0xFFE7DEFF),
      secondaryContainer: const Color(0xFFEFE6DA),
      onSecondaryContainer: const Color(0xFF3A2F22),
      surfaceContainer: const Color(0xFFF2ECE5),
      surfaceContainerLow: const Color(0xFFF7F2EC),
    );

    final base = ThemeData(
      colorScheme: colorScheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        errorMaxLines: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(fontSize: 12, fontWeight: FontWeight.w700);
          }
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
        }),
        indicatorColor: colorScheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.onPrimaryContainer);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant);
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: colorScheme.primaryContainer,
          selectedForegroundColor: colorScheme.onPrimaryContainer,
        ),
      ),
    );

    final textTheme = GoogleFonts.figtreeTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: textTheme,
      extensions: const [
        EventColors.light,
        StatusColors.light,
        AdminColors.light,
        DutyColors.light,
      ],
      appBarTheme: AppBarTheme(
        titleTextStyle: textTheme.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // TODO: add dark theme
}
