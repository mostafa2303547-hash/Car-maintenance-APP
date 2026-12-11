// MyCar themes: dark (main) and light (option), built from the same tokens.
// main.dart: MaterialApp(theme: AppTheme.light, darkTheme: AppTheme.dark,
//            themeMode: ThemeMode.dark)
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);
  static ThemeData get light => _build(AppColors.light, Brightness.light);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final text = AppText.textTheme(c.ink);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      primaryContainer: c.brandSoft,
      onPrimaryContainer: c.brandText,
      secondary: c.brandText,
      onSecondary: c.bg,
      secondaryContainer: c.brandSoft,
      onSecondaryContainer: c.brandText,
      tertiary: c.ok,
      onTertiary: c.bg,
      error: c.danger,
      onError: c.onDanger,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.bg,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceHigh,
      surfaceContainerHighest: c.surfaceHigh,
      outline: c.lineStrong,
      outlineVariant: c.line,
      shadow: const Color(0xFF000000),
      scrim: c.scrim,
      inverseSurface: c.ink,
      onInverseSurface: c.bg,
      inversePrimary: c.brandText,
      surfaceTint: const Color(0x00000000),
    );

    final rMd = BorderRadius.circular(AppRadius.md);
    const buttonSize = Size(64, AppSize.touch);
    const buttonPadding = EdgeInsetsDirectional.symmetric(
      horizontal: AppSpace.s6,
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: rMd);

    OutlineInputBorder field(Color color, double width) => OutlineInputBorder(
      borderRadius: rMd,
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppText.fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: c.bg,
      extensions: [c],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: const Color(0x00000000),
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: isLight ? 1 : 0,
        shadowColor: const Color(0x290F1B33),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: c.line),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.brandText,
          side: BorderSide(color: c.lineStrong),
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.brandText,
          minimumSize: const Size(AppSize.touch, AppSize.touch),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.s3,
          ),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surfaceHigh,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.s3,
          vertical: 14,
        ),
        border: field(c.lineStrong, 1),
        enabledBorder: field(c.lineStrong, 1),
        disabledBorder: field(c.line, 1),
        focusedBorder: field(c.brand, 2),
        errorBorder: field(c.danger, 2),
        focusedErrorBorder: field(c.danger, 2),
        labelStyle: text.bodyLarge?.copyWith(color: c.inkMuted),
        // Flutter shrinks the floating label to 75%, so keep it at 16 here.
        floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
          final color = states.contains(WidgetState.error)
              ? c.danger
              : states.contains(WidgetState.focused)
              ? c.brandText
              : c.inkMuted;
          return text.bodyLarge!.copyWith(color: color);
        }),
        hintStyle: text.bodyLarge?.copyWith(color: c.inkMuted),
        suffixStyle: text.bodyMedium?.copyWith(color: c.inkMuted),
        helperStyle: text.bodyMedium?.copyWith(color: c.inkMuted),
        errorStyle: text.bodyMedium?.copyWith(color: c.danger),
        helperMaxLines: 2,
        errorMaxLines: 2,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.brand,
        disabledColor: c.surfaceHigh,
        labelStyle: text.labelLarge?.copyWith(color: c.ink),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: c.onBrand),
        checkmarkColor: c.onBrand,
        showCheckmark: false,
        side: BorderSide(color: c.lineStrong),
        shape: RoundedRectangleBorder(borderRadius: rMd),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s1),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppSize.nav,
        backgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: isLight ? 1 : 0,
        shadowColor: const Color(0x290F1B33),
        indicatorColor: c.brandSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSize.icon,
            color: states.contains(WidgetState.selected)
                ? c.brandText
                : c.inkMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? text.labelSmall?.copyWith(
                  color: c.brandText,
                  fontWeight: FontWeight.w700,
                )
              : text.labelSmall?.copyWith(color: c.inkMuted),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: const Color(0x00000000),
        labelColor: c.onBrand,
        unselectedLabelColor: c.inkMuted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicator: BoxDecoration(
          color: c.brand,
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        barrierColor: c.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.inkMuted),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: const Color(0x00000000),
        modalBarrierColor: c.scrim,
        showDragHandle: true,
        dragHandleColor: c.lineStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceHigh,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.ink),
        actionTextColor: c.brandText,
        shape: RoundedRectangleBorder(borderRadius: rMd),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.brand,
        linearTrackColor: c.surfaceHigh,
        circularTrackColor: c.surfaceHigh,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onBrand : c.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.brand : c.surfaceHigh,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.brand : c.lineStrong,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.inkMuted,
        textColor: c.ink,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodyMedium?.copyWith(color: c.inkMuted),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.s4,
        ),
      ),
      iconTheme: IconThemeData(color: c.ink, size: AppSize.icon),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.brand,
        foregroundColor: c.onBrand,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }
}
