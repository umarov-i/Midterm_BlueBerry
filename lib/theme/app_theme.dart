import 'package:material_ui/material_ui.dart';

// Owner: Elshod. Colors and text styles picked from the Figma frames.
// Screens take colors from context.colors or Theme.of(context), never
// hardcoded values, so they work in the light and the dark theme.

/// The app's colors, once for each theme. They are a theme extension, so a
/// widget that reads `context.colors` gets the set of the current theme.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.navBar,
    required this.border,
    required this.inputBorder,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.primary,
    required this.primarySoft,
    required this.cancelled,
    required this.cancelledSoft,
    required this.roomChange,
    required this.roomChangeSoft,
    required this.noteSoft,
    required this.free,
    required this.freeSoft,
  });

  /// The colors of the Figma frames. [textFaint] is a little lighter than in
  /// Figma, so small text is easy to read.
  static const dark = AppColors(
    background: Color(0xFF0B0D11),
    surface: Color(0xFF14171D),
    surfaceRaised: Color(0xFF1C2027),
    navBar: Color(0xFF0E1015),
    border: Color(0xFF262B33),
    inputBorder: Color(0xFF323843),
    text: Color(0xFFF2F4F7),
    textMuted: Color(0xFF8C93A0),
    textFaint: Color(0xFF7C8390),
    primary: Color(0xFF4C8DFF),
    primarySoft: Color(0xFF132443),
    cancelled: Color(0xFFF25C5C),
    cancelledSoft: Color(0xFF2E1517),
    roomChange: Color(0xFFF4B740),
    roomChangeSoft: Color(0xFF2E2512),
    noteSoft: Color(0xFF1F2329),
    free: Color(0xFF3DD68C),
    freeSoft: Color(0xFF12291F),
  );

  /// Darker blue, red, amber and green, so text stays readable on white.
  static const light = AppColors(
    background: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFEDF0F4),
    navBar: Color(0xFFFFFFFF),
    border: Color(0xFFDDE2E9),
    inputBorder: Color(0xFFC3CAD5),
    text: Color(0xFF14171D),
    textMuted: Color(0xFF4F5765),
    textFaint: Color(0xFF636B79),
    primary: Color(0xFF1D5FD6),
    primarySoft: Color(0xFFE3EDFF),
    cancelled: Color(0xFFC02626),
    cancelledSoft: Color(0xFFFDE8E8),
    roomChange: Color(0xFF8A5300),
    roomChangeSoft: Color(0xFFFFF1D6),
    noteSoft: Color(0xFFE9ECF1),
    free: Color(0xFF0B7043),
    freeSoft: Color(0xFFDDF5E8),
  );

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color navBar;
  final Color border;
  final Color inputBorder;

  final Color text;
  final Color textMuted;
  final Color textFaint;

  final Color primary;
  final Color primarySoft;

  // Update types (tag text and tag background).
  final Color cancelled;
  final Color cancelledSoft;
  final Color roomChange;
  final Color roomChangeSoft;
  Color get deadline => primary;
  Color get deadlineSoft => primarySoft;
  Color get note => textMuted;
  final Color noteSoft;

  // Free rooms: green for an hour or more, amber for less.
  final Color free;
  final Color freeSoft;

  /// Required by [ThemeExtension]. The app only uses the two whole sets, so
  /// there is no single color to change.
  @override
  AppColors copyWith() => this;

  /// The colors part of the way to [other], for the short fade when the theme
  /// changes.
  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color from, Color to) => Color.lerp(from, to, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      navBar: mix(navBar, other.navBar),
      border: mix(border, other.border),
      inputBorder: mix(inputBorder, other.inputBorder),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      textFaint: mix(textFaint, other.textFaint),
      primary: mix(primary, other.primary),
      primarySoft: mix(primarySoft, other.primarySoft),
      cancelled: mix(cancelled, other.cancelled),
      cancelledSoft: mix(cancelledSoft, other.cancelledSoft),
      roomChange: mix(roomChange, other.roomChange),
      roomChangeSoft: mix(roomChangeSoft, other.roomChangeSoft),
      noteSoft: mix(noteSoft, other.noteSoft),
      free: mix(free, other.free),
      freeSoft: mix(freeSoft, other.freeSoft),
    );
  }
}

/// `context.colors.primary`: the colors of the current theme.
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light, AppColors.light);
  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);

  /// Both themes have the same shapes and sizes, and differ only in [colors].
  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: Colors.white,
      primaryContainer: colors.primarySoft,
      onPrimaryContainer: colors.primary,
      secondary: colors.roomChange,
      onSecondary: colors.background,
      error: colors.cancelled,
      onError: colors.background,
      surface: colors.background,
      onSurface: colors.text,
      onSurfaceVariant: colors.textMuted,
      surfaceContainerLowest: colors.navBar,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surfaceRaised,
      outline: colors.inputBorder,
      outlineVariant: colors.border,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.inputBorder),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: _textTheme(colors),
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.textFaint),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.cancelled),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.cancelled, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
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
          foregroundColor: colors.text,
          side: BorderSide(color: colors.inputBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: colors.surface,
          foregroundColor: colors.textMuted,
          selectedBackgroundColor: colors.primary,
          selectedForegroundColor: Colors.white,
          side: BorderSide(color: colors.inputBorder),
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      // FilterChip on Deadlines and ChoiceChip on Free rooms and Post update.
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.primarySoft,
        showCheckmark: false,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.inputBorder,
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
                ? colors.text
                : colors.textMuted,
          ),
        ),
      ),
      // Updates / Deadlines tabs on Course detail.
      tabBarTheme: TabBarThemeData(
        labelColor: colors.text,
        unselectedLabelColor: colors.textFaint,
        indicatorColor: colors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: colors.border,
        labelStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      // Update cards expand in place, without the default borders.
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        iconColor: colors.textMuted,
        collapsedIconColor: colors.textFaint,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.border,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceRaised,
        contentTextStyle: TextStyle(color: colors.text, fontSize: 15),
        actionTextColor: colors.primary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.navBar,
        indicatorColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.textFaint,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.textFaint,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border),
    );
  }

  /// Text sizes from the Figma frames. Screens use them as
  /// `Theme.of(context).textTheme.headlineMedium`.
  static TextTheme _textTheme(AppColors colors) => TextTheme(
    // Page titles: "Today, Oct 22", "Deadlines", "Free rooms".
    headlineMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: colors.text,
      height: 1.15,
    ),
    // Course and room titles on their own screens.
    headlineSmall: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: colors.text,
    ),
    // Big text on cards, such as the room name on Free rooms.
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: colors.text,
    ),
    // Card headlines: "Lab 3 submission".
    titleMedium: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: colors.text,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: colors.text),
    bodyMedium: TextStyle(fontSize: 15, color: colors.textMuted),
    bodySmall: TextStyle(fontSize: 13, color: colors.textFaint),
    // Section labels: "TODAY'S CLASSES".
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.2,
      color: colors.textMuted,
    ),
    // Tags: "ROOM CHANGE".
    labelSmall: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
    ),
  );
}
