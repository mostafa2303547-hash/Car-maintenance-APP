import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'glass.dart';
import 'platform.dart';

/// A short confirmation after an action ("Link sent. Check your email.").
/// - iOS 26: a glass capsule with an `ok` check near the bottom, for about
///   3 seconds.
/// - Android 12+: a snackbar in inverse colours (`ink` fill, `bg` text) with
///   an OK action.
void showAppToast(BuildContext context, String message) {
  if (context.isCupertino) {
    _GlassToast.show(context, message);
    return;
  }
  final c = context.colors;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      // With an action Flutter keeps a snackbar until it is tapped; a toast
      // goes by itself (it otherwise sat over Home's Scan button).
      persist: false,
      backgroundColor: c.ink,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      content: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.bg),
      ),
      action: SnackBarAction(
        label: MaterialLocalizations.of(context).okButtonLabel,
        textColor: c.brandSoft,
        onPressed: () {},
      ),
    ),
  );
}

class _GlassToast extends StatefulWidget {
  const _GlassToast({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  static const visibleFor = Duration(seconds: 3);
  static OverlayEntry? _current;

  static void show(BuildContext context, String message) {
    _current?.remove();
    _current = null;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _GlassToast(
        message: message,
        onDone: () {
          if (_current == entry) {
            entry.remove();
            _current = null;
          }
        },
      ),
    );
    _current = entry;
    Overlay.of(context).insert(entry);
  }

  @override
  State<_GlassToast> createState() => _GlassToastState();
}

class _GlassToastState extends State<_GlassToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    if (context.reduceMotion) {
      _fade.value = 1;
    } else {
      _fade.forward();
    }
    _timer = Timer(_GlassToast.visibleFor, () async {
      if (!context.reduceMotion) await _fade.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PositionedDirectional(
      start: AppSpace.s4,
      end: AppSpace.s4,
      bottom: AppSpace.s6,
      child: SafeArea(
        top: false,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: Semantics(
              liveRegion: true,
              child: GlassSurface(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 20,
                  vertical: AppSpace.s3,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: c.ok,
                      size: AppSize.iconSmall,
                    ),
                    const SizedBox(width: AppSpace.s2),
                    Flexible(
                      child: DefaultTextStyle(
                        style: AppText.iosLink.copyWith(color: c.ink),
                        child: Text(widget.message),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
