import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'app_buttons.dart';
import 'app_screen_title.dart';
import 'glass.dart';
import 'platform.dart';

/// An icon action in a page's top bar. [onPressed] gets the button's own
/// context, so a sheet can grow out of it (see the car switcher).
class AppBarAction {
  const AppBarAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final void Function(BuildContext button) onPressed;
}

/// A scrolling screen with the platform's top bar:
///
/// - iOS 26: no bar background. Actions float in glass circles, the large
///   title scrolls with the content and, as it goes under the bar, the
///   title moves into a centred glass capsule.
/// - Android 12+: the large flexible top app bar (icon row, then the 28
///   headline) that collapses to a small bar on scroll.
///
/// [pushed] screens get a back button as their leading action. The list
/// leaves room for the iOS tab bar and an Android floating button.
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    required this.children,
    this.floatingActionButton,
    this.pushed = false,
  });

  final String title;
  final String? subtitle;
  final AppBarAction? leading;
  final List<AppBarAction> actions;
  final List<Widget> children;
  final Widget? floatingActionButton;
  final bool pushed;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  /// How far the large title has gone under the iOS bar, 0 to 1.
  final _collapse = ValueNotifier<double>(0);

  /// Scroll distance over which the iOS large title hands over to the
  /// capsule (about one large-title line).
  static const _collapseDistance = 44.0;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _collapse.value = (notification.metrics.pixels / _collapseDistance).clamp(
        0.0,
        1.0,
      );
    }
    return false;
  }

  @override
  void dispose() {
    _collapse.dispose();
    super.dispose();
  }

  double _bottomRoom(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom +
      AppSpace.s8 +
      (widget.floatingActionButton != null && !context.isCupertino
          ? AppSize.buttonAndroid + AppSpace.s4
          : 0);

  @override
  Widget build(BuildContext context) =>
      context.isCupertino ? _ios(context) : _android(context);

  Widget _list(BuildContext context) => SliverPadding(
    padding: EdgeInsetsDirectional.fromSTEB(
      AppSpace.s4,
      0,
      AppSpace.s4,
      _bottomRoom(context),
    ),
    sliver: SliverList.list(children: widget.children),
  );

  Widget _ios(BuildContext context) {
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    const barHeight = AppSize.touchIos;
    final leading =
        widget.leading ??
        (widget.pushed
            ? AppBarAction(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: (_) => Navigator.maybePop(context),
              )
            : null);

    Widget circle(AppBarAction action) => Builder(
      builder: (button) => AppIconButton(
        icon: action.icon,
        tooltip: action.tooltip,
        onPressed: () => action.onPressed(button),
      ),
    );

    return Scaffold(
      floatingActionButton: widget.floatingActionButton,
      body: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpace.s4,
                    top + AppSpace.s2 + barHeight + AppSpace.s2,
                    AppSpace.s4,
                    AppSpace.s4,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _collapse,
                      builder: (context, t, child) => ExcludeSemantics(
                        excluding: t >= 0.5,
                        child: Opacity(opacity: 1 - t, child: child),
                      ),
                      child: AppScreenTitle(
                        title: widget.title,
                        subtitle: widget.subtitle,
                      ),
                    ),
                  ),
                ),
                _list(context),
              ],
            ),
          ),
          PositionedDirectional(
            top: top + AppSpace.s2,
            start: AppSpace.s4,
            end: AppSpace.s4,
            child: SizedBox(
              height: barHeight,
              child: Row(
                children: [
                  if (leading != null)
                    circle(leading)
                  else if (widget.actions.isNotEmpty)
                    const SizedBox(width: AppSize.touchIos),
                  Expanded(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _collapse,
                      builder: (context, t, _) => IgnorePointer(
                        child: ExcludeSemantics(
                          excluding: t < 0.5,
                          child: Opacity(
                            opacity: t,
                            child: Transform.scale(
                              scale: 0.9 + 0.1 * t,
                              child: Center(
                                child: Padding(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal: AppSpace.s2,
                                      ),
                                  child: GlassSurface(
                                    padding:
                                        const EdgeInsetsDirectional.symmetric(
                                          horizontal: AppSpace.s4,
                                          vertical: AppSpace.s2,
                                        ),
                                    child: Text(
                                      widget.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.iosInlineTitle.copyWith(
                                        color: c.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final (i, action) in widget.actions.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpace.s2),
                    circle(action),
                  ],
                  // Keep the capsule centred when only one side has buttons.
                  if (widget.actions.isEmpty && leading != null)
                    const SizedBox(width: AppSize.touchIos),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _android(BuildContext context) {
    final c = context.colors;
    final leading =
        widget.leading ??
        (widget.pushed
            ? AppBarAction(
                icon: Icons.arrow_back_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: (_) => Navigator.maybePop(context),
              )
            : null);

    Widget button(AppBarAction action) => Builder(
      builder: (button) => IconButton(
        tooltip: action.tooltip,
        onPressed: () => action.onPressed(button),
        icon: Icon(action.icon),
      ),
    );

    return Scaffold(
      floatingActionButton: widget.floatingActionButton,
      body: SafeArea(
        top: false,
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // The expanded title is the design system's Android screen
            // title, 28/36 bold (SliverAppBar.large reads headlineMedium),
            // right under the actions row as in the canvas.
            Theme(
              data: Theme.of(context).copyWith(
                // Without the theme's single titleTextStyle, the large bar
                // uses headlineMedium expanded and titleLarge collapsed.
                appBarTheme: AppBarTheme(
                  backgroundColor: c.bg,
                  foregroundColor: c.ink,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  centerTitle: false,
                ),
                textTheme: Theme.of(context).textTheme.copyWith(
                  headlineMedium: AppText.m3HeadlineLarge.copyWith(
                    color: c.ink,
                  ),
                ),
              ),
              child: SliverAppBar.large(
                expandedHeight: 120,
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: c.bg,
                surfaceTintColor: c.bg.withValues(alpha: 0),
                scrolledUnderElevation: 0,
                leading: leading == null ? null : button(leading),
                actions: [
                  for (final action in widget.actions) button(action),
                  const SizedBox(width: AppSpace.s1),
                ],
                title: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (widget.subtitle != null)
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.s4,
                  0,
                  AppSpace.s4,
                  AppSpace.s4,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    widget.subtitle!,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: c.inkMuted),
                  ),
                ),
              ),
            _list(context),
          ],
        ),
      ),
    );
  }
}

/// A card that groups one topic, per platform:
/// - iOS 26: glass (content scrolls behind it), radius 24.
/// - Android 12+: solid `surfaceHigh`, radius 24, no border.
/// An optional [title] row with an [action] at its end ("See all").
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    this.title,
    this.action,
    required this.child,
  });

  final String? title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: AppSpace.s3),
        ],
        child,
      ],
    );
    const radius = BorderRadius.all(Radius.circular(AppRadius.xl));
    if (context.isCupertino) {
      return GlassSurface(
        borderRadius: radius,
        padding: const EdgeInsetsDirectional.all(AppSpace.s4),
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: radius),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s4),
        child: content,
      ),
    );
  }
}
