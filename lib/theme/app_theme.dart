import 'package:material_ui/material_ui.dart';

// Owner: Elshod. Colors and text styles picked from the Figma frames.
// Screens take colors from Theme.of(context) or AppColors, never hardcoded
// values.

abstract final class AppColors {
  static const background = Color(0xFF0B0D11);
  static const surface = Color(0xFF14171D);
  static const surfaceRaised = Color(0xFF1C2027);
  static const navBar = Color(0xFF0E1015);
  static const border = Color(0xFF262B33);
  static const inputBorder = Color(0xFF323843);

  static const text = Color(0xFFF2F4F7);
  static const textMuted = Color(0xFF8C93A0);
  static const textFaint = Color(0xFF5C6370);

  static const primary = Color(0xFF4C8DFF);
  static const primarySoft = Color(0xFF132443);

  // Update types (tag text and tag background).
  static const cancelled = Color(0xFFF25C5C);
  static const cancelledSoft = Color(0xFF2E1517);
  static const roomChange = Color(0xFFF4B740);
  static const roomChangeSoft = Color(0xFF2E2512);
  static const deadline = primary;
  static const deadlineSoft = primarySoft;
  static const note = textMuted;
  static const noteSoft = Color(0xFF1F2329);

  // Free rooms: green for an hour or more, amber for less.
  static const free = Color(0xFF3DD68C);
  static const freeSoft = Color(0xFF12291F);
}

abstract final class AppTheme {
  static final ThemeData dark = _buildDark();

  static ThemeData _buildDark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.primary,
      secondary: AppColors.roomChange,
      error: AppColors.cancelled,
      surface: AppColors.background,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textMuted,
      surfaceContainerLowest: AppColors.navBar,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surfaceRaised,
      outline: AppColors.inputBorder,
      outlineVariant: AppColors.border,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.inputBorder),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(color: AppColors.textFaint),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.cancelled),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.cancelled, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.inputBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textMuted,
          selectedBackgroundColor: AppColors.primary,
          selectedForegroundColor: Colors.white,
          side: const BorderSide(color: AppColors.inputBorder),
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      // FilterChip on Deadlines and ChoiceChip on Free rooms and Post update.
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primarySoft,
        showCheckmark: false,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.inputBorder,
            width: 1.5,
          ),
        ),
        // Chips read the label color as a WidgetStateColor, so the color
        // changes with the selection while the rest of the style stays.
        labelStyle: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.text
                : AppColors.textMuted,
          ),
        ),
      ),
      // Updates / Deadlines tabs on Course detail.
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.text,
        unselectedLabelColor: AppColors.textFaint,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: AppColors.border,
        labelStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      // Update cards expand in place, without the default borders.
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
        tilePadding: EdgeInsets.fromLTRB(18, 8, 18, 8),
        childrenPadding: EdgeInsets.fromLTRB(18, 0, 18, 16),
        iconColor: AppColors.textMuted,
        collapsedIconColor: AppColors.textFaint,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.border,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: TextStyle(color: AppColors.text, fontSize: 15),
        actionTextColor: AppColors.primary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBar,
        indicatorColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textFaint,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textFaint,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border),
    );
  }

  /// Text sizes from the Figma frames. Screens use them as
  /// `Theme.of(context).textTheme.headlineMedium`.
  static const _textTheme = TextTheme(
    // Page titles: "Today, Oct 22", "Deadlines", "Free rooms".
    headlineMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
      height: 1.15,
    ),
    // Course and room titles on their own screens.
    headlineSmall: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
    ),
    // Big text on cards, such as the room name on Free rooms.
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
    ),
    // Card headlines: "Lab 3 submission".
    titleMedium: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: AppColors.text,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: AppColors.text),
    bodyMedium: TextStyle(fontSize: 15, color: AppColors.textMuted),
    bodySmall: TextStyle(fontSize: 13, color: AppColors.textFaint),
    // Section labels: "TODAY'S CLASSES".
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.2,
      color: AppColors.textMuted,
    ),
    // Tags: "ROOM CHANGE".
    labelSmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
    ),
  );
}
