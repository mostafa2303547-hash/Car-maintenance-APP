// MyCar colour tokens, from the design system's tokens.json.
// Screens never write colours: use Theme.of(context).colorScheme or context.colors.
import 'package:material_ui/material_ui.dart';

/// Every colour token, for one theme. Registered as a ThemeExtension by AppTheme.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.brand,
    required this.brandDeep,
    required this.onBrand,
    required this.brandText,
    required this.brandSoft,
    required this.focusRing,
    required this.ok,
    required this.okSoft,
    required this.warn,
    required this.warnSoft,
    required this.danger,
    required this.dangerSoft,
    required this.onDanger,
    required this.neutral,
    required this.neutralSoft,
    required this.scrim,
    required this.glassFill,
    required this.glassStroke,
    required this.glassSelect,
    required this.glassShadow,
  });

  /// Page background behind every screen (Flutter: colorScheme.surface, Scaffold).
  final Color bg;

  /// Cards, bottom navigation bar, dialogs and sheets (Flutter: surfaceContainerLow).
  final Color surface;

  /// Raised or filled areas on a card: text fields, unselected chips, icon tiles, chart tracks, the grey status chip (Flutter: surfaceContainerHighest).
  final Color surfaceHigh;

  /// Card borders and dividers (1px). Decorative only, never the only edge of a control (Flutter: outlineVariant).
  final Color line;

  /// Borders of text fields and outlined buttons; at least 3:1 on bg, surface and surface-high in both themes (Flutter: outline).
  final Color lineStrong;

  /// Titles and body text on bg, surface and surface-high. In light this is the dark navy title colour (Flutter: onSurface).
  final Color ink;

  /// Secondary text: dates, helper text, captions, unselected nav labels, the grey status chip text; on bg, surface and surface-high (Flutter: onSurfaceVariant).
  final Color inkMuted;

  /// The MyCar blue as a FILL: filled buttons, selected chips, switches, progress, focused field border. Never as small text in dark (use brand-text) (Flutter: primary).
  final Color brand;

  /// Pressed state of brand fills, and the far end of the one allowed gradient (the odometer card).
  final Color brandDeep;

  /// Text and icons on a brand or brand-deep fill (Flutter: onPrimary).
  final Color onBrand;

  /// Blue as TEXT or icon: text buttons, links, selected tab and nav label, icons in icon tiles; on bg, surface, surface-high and brand-soft.
  final Color brandText;

  /// Tinted ground behind brand-text: icon tiles, the selected nav item pill, selected filter chip (Flutter: primaryContainer).
  final Color brandSoft;

  /// Keyboard and accessibility focus: a solid 2px ring with a 2px gap; 3:1 on every surface.
  final Color focusRing;

  /// Status 'Not yet due' (green): chip text and icon, on ok-soft, surface and bg.
  final Color ok;

  /// Ground of the 'Not yet due' chip.
  final Color okSoft;

  /// Status 'Approaching' (orange): chip text and icon, on warn-soft, surface and bg.
  final Color warn;

  /// Ground of the 'Approaching' chip.
  final Color warnSoft;

  /// Status 'Due' (red), field errors, the delete action text (Flutter: error); on danger-soft, surface and bg.
  final Color danger;

  /// Ground of the 'Due' chip and of the delete confirmation icon.
  final Color dangerSoft;

  /// Text on a danger fill (the filled Delete button in a confirm dialog) (Flutter: onError).
  final Color onDanger;

  /// Status 'No parts yet' (grey): chip text and icon, on neutral-soft.
  final Color neutral;

  /// Ground of the 'No parts yet' chip.
  final Color neutralSoft;

  /// Behind dialogs and bottom sheets.
  final Color scrim;

  /// iOS 26 only. Liquid Glass tint, always with a backdrop blur
  /// (AppBlur.glass) behind it.
  final Color glassFill;

  /// iOS 26 only. 1px edge highlight that makes glass read as a solid object.
  final Color glassStroke;

  /// iOS 26 only. The pill behind the selected item on glass.
  final Color glassSelect;

  /// iOS 26 only. Shadow under every glass element (0 8 32).
  final Color glassShadow;

  /// Dark theme (main).
  static const dark = AppColors(
    bg: Color(0xFF0E1522),
    surface: Color(0xFF182134),
    surfaceHigh: Color(0xFF222D44),
    line: Color(0xFF2C3850),
    lineStrong: Color(0xFF7082A8),
    ink: Color(0xFFEEF3FB),
    inkMuted: Color(0xFF9AA8C0),
    brand: Color(0xFF2F6FE8),
    brandDeep: Color(0xFF1D4FC4),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFF7AA9FF),
    brandSoft: Color(0xFF1B3263),
    focusRing: Color(0xFF7AA9FF),
    ok: Color(0xFF4ADE80),
    okSoft: Color(0xFF11321F),
    warn: Color(0xFFFB923C),
    warnSoft: Color(0xFF3A2212),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF3B1518),
    onDanger: Color(0xFF1A0A0B),
    neutral: Color(0xFF9AA8C0),
    neutralSoft: Color(0xFF222D44),
    scrim: Color(0xA3040812),
    glassFill: Color(0x8C182134),
    glassStroke: Color(0x1FFFFFFF),
    glassSelect: Color(0x1AFFFFFF),
    glassShadow: Color(0x66000000),
  );

  /// Light theme (option).
  static const light = AppColors(
    bg: Color(0xFFF3F6FB),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEEF2F8),
    line: Color(0xFFDDE3EE),
    lineStrong: Color(0xFF7D899F),
    ink: Color(0xFF0F1B33),
    inkMuted: Color(0xFF56627A),
    brand: Color(0xFF1F5FD6),
    brandDeep: Color(0xFF16479F),
    onBrand: Color(0xFFFFFFFF),
    brandText: Color(0xFF1F5FD6),
    brandSoft: Color(0xFFE3ECFD),
    focusRing: Color(0xFF1F5FD6),
    ok: Color(0xFF15803D),
    okSoft: Color(0xFFDCFCE7),
    warn: Color(0xFFB3390A),
    warnSoft: Color(0xFFFFEDD5),
    danger: Color(0xFFC81E1E),
    dangerSoft: Color(0xFFFEE2E2),
    onDanger: Color(0xFFFFFFFF),
    neutral: Color(0xFF56627A),
    neutralSoft: Color(0xFFEEF2F8),
    scrim: Color(0x660F1B33),
    glassFill: Color(0x9EFFFFFF),
    glassStroke: Color(0xB3FFFFFF),
    glassSelect: Color(0x0F0F1B33),
    glassShadow: Color(0x1F0F1B33),
  );

  @override
  AppColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceHigh,
    Color? line,
    Color? lineStrong,
    Color? ink,
    Color? inkMuted,
    Color? brand,
    Color? brandDeep,
    Color? onBrand,
    Color? brandText,
    Color? brandSoft,
    Color? focusRing,
    Color? ok,
    Color? okSoft,
    Color? warn,
    Color? warnSoft,
    Color? danger,
    Color? dangerSoft,
    Color? onDanger,
    Color? neutral,
    Color? neutralSoft,
    Color? scrim,
    Color? glassFill,
    Color? glassStroke,
    Color? glassSelect,
    Color? glassShadow,
  }) {
    return AppColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      brand: brand ?? this.brand,
      brandDeep: brandDeep ?? this.brandDeep,
      onBrand: onBrand ?? this.onBrand,
      brandText: brandText ?? this.brandText,
      brandSoft: brandSoft ?? this.brandSoft,
      focusRing: focusRing ?? this.focusRing,
      ok: ok ?? this.ok,
      okSoft: okSoft ?? this.okSoft,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      onDanger: onDanger ?? this.onDanger,
      neutral: neutral ?? this.neutral,
      neutralSoft: neutralSoft ?? this.neutralSoft,
      scrim: scrim ?? this.scrim,
      glassFill: glassFill ?? this.glassFill,
      glassStroke: glassStroke ?? this.glassStroke,
      glassSelect: glassSelect ?? this.glassSelect,
      glassShadow: glassShadow ?? this.glassShadow,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandText: Color.lerp(brandText, other.brandText, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      okSoft: Color.lerp(okSoft, other.okSoft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnSoft: Color.lerp(warnSoft, other.warnSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralSoft: Color.lerp(neutralSoft, other.neutralSoft, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassStroke: Color.lerp(glassStroke, other.glassStroke, t)!,
      glassSelect: Color.lerp(glassSelect, other.glassSelect, t)!,
      glassShadow: Color.lerp(glassShadow, other.glassShadow, t)!,
    );
  }
}

/// `context.colors.brandText`, `context.colors.okSoft`, ...
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
