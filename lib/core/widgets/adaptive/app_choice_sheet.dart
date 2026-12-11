import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'app_list_group.dart';
import 'glass.dart';
import 'platform.dart';

/// Lets the user pick one of [options] (value and label); the current one
/// has a check. Returns the picked value, or null when dismissed.
/// - iOS 26: a floating glass sheet.
/// - Android 12+: a bottom sheet with a drag handle.
Future<T?> showAppChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T selected,
}) {
  final ios = context.isCupertino;
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: !ios,
    backgroundColor: ios ? const Color(0x00000000) : null,
    elevation: ios ? 0 : null,
    builder: (sheetContext) {
      final c = sheetContext.colors;
      final list = AppListGroup(
        children: [
          for (final (value, label) in options)
            Semantics(
              selected: value == selected,
              child: AppListRow(
                title: label,
                showChevron: false,
                onTap: () => Navigator.pop(sheetContext, value),
                trailing: value == selected
                    ? Icon(Icons.check_rounded, color: c.brandText)
                    : null,
              ),
            ),
        ],
      );
      final heading = Semantics(
        header: true,
        child: Text(
          title,
          textAlign: ios ? TextAlign.center : TextAlign.start,
          style: ios
              ? AppText.iosInlineTitle.copyWith(color: c.ink)
              : Theme.of(sheetContext).textTheme.titleLarge,
        ),
      );
      final column = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          const SizedBox(height: AppSpace.s3),
          list,
        ],
      );
      if (!ios) {
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpace.s4,
            0,
            AppSpace.s4,
            AppSpace.s6,
          ),
          child: SingleChildScrollView(child: column),
        );
      }
      return Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s2),
        child: GlassSurface(
          strong: true,
          borderRadius: BorderRadius.circular(AppRadius.xxxl),
          padding: const EdgeInsetsDirectional.all(AppSpace.s4),
          child: SingleChildScrollView(child: column),
        ),
      );
    },
  );
}
