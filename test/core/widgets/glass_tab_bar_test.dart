import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/widgets/adaptive/glass_tab_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> pumpShell(
    WidgetTester tester, {
    String language = 'en',
    Size size = const Size(390, 844),
  }) => pumpApp(
    tester,
    initialRoute: AppRoutes.main,
    platform: TargetPlatform.iOS,
    language: language,
    size: size,
    cars: [testCar('c1', name: 'Toyota Corolla')],
  );

  double x(WidgetTester tester, String label) => tester
      .getCenter(
        find
            .descendant(
              of: find.byType(GlassTabBar),
              matching: find.text(label),
            )
            .first,
      )
      .dx;

  testWidgets('iOS uses the glass tab bar, not the Material bar', (
    tester,
  ) async {
    await pumpShell(tester);
    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    for (final label in ['Home', 'Maintenance', 'Services', 'More']) {
      expect(
        find.descendant(
          of: find.byType(GlassTabBar),
          matching: find.text(label),
        ),
        findsWidgets,
      );
    }
  });

  testWidgets('tapping a tab opens it', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.text('More').first);
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('dragging the lens and letting go picks the tab under it', (
    tester,
  ) async {
    await pumpShell(tester);
    final gesture = await tester.startGesture(
      Offset(x(tester, 'Home'), tester.getCenter(find.byType(GlassTabBar)).dy),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Lifted: the magnified copy of the icons shows inside the lens.
    expect(find.text('Home'), findsNWidgets(2));
    await gesture.moveTo(
      Offset(x(tester, 'More'), tester.getCenter(find.byType(GlassTabBar)).dy),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    // Settled: the lens is gone.
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('dragging past the end stretches but stays on the last tab', (
    tester,
  ) async {
    await pumpShell(tester);
    final bar = tester.getRect(find.byType(GlassTabBar));
    final gesture = await tester.startGesture(bar.center);
    await gesture.moveTo(Offset(bar.right + 80, bar.center.dy));
    await tester.pump(const Duration(milliseconds: 200));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the tab order flips in Arabic', (tester) async {
    await pumpShell(tester, language: 'ar');
    expect(x(tester, 'الرئيسية'), greaterThan(x(tester, 'المزيد')));
  });

  testWidgets('screen readers see four buttons, the open one selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpShell(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Home').last),
      matchesSemantics(
        label: 'Home',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('scrolling a page down shrinks the bar, up brings it back', (
    tester,
  ) async {
    await pumpShell(tester, size: const Size(390, 500));
    GlassTabBar bar() => tester.widget(find.byType(GlassTabBar));
    // Settings is longer than the screen.
    await tester.tap(find.text('More').first);
    await tester.pumpAndSettle();
    expect(bar().selectedIndex, 3);
    final list = find.byType(CustomScrollView).hitTestable().first;
    await tester.drag(list, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(bar().minimized, isTrue);
    await tester.drag(list, const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(bar().minimized, isFalse);
  });
}
