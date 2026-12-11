import 'package:car_maintenance/core/theme/app_scroll_behavior.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// A long list under the app's scroll behavior on [platform].
Widget _list(TargetPlatform platform) => MaterialApp(
  theme: AppTheme.dark.copyWith(platform: platform),
  scrollBehavior: const AppScrollBehavior(),
  home: Scaffold(
    body: ListView(
      children: [
        for (var i = 0; i < 50; i++) SizedBox(height: 60, child: Text('$i')),
      ],
    ),
  ),
);

/// The physics the app's behavior gives the list.
ScrollPhysics physicsOf(WidgetTester tester) {
  final context = tester.element(find.byType(ListView));
  return ScrollConfiguration.of(context).getScrollPhysics(context);
}

void main() {
  testWidgets('Android: no stretch and no glow, lists stop at their ends', (
    tester,
  ) async {
    await tester.pumpWidget(_list(TargetPlatform.android));
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(find.byType(GlowingOverscrollIndicator), findsNothing);

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(physicsOf(tester), isA<ClampingScrollPhysics>());

    // Pulling down at the top leaves the list where it is.
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pump();
    expect(scrollable.position.pixels, 0);
    expect(tester.getTopLeft(find.text('0')).dy, 0);
  });

  testWidgets('iOS keeps its bounce', (tester) async {
    await tester.pumpWidget(_list(TargetPlatform.iOS));
    expect(physicsOf(tester), isA<BouncingScrollPhysics>());
  });

  test('buildOverscrollIndicator adds nothing around the list', () {
    const behavior = AppScrollBehavior();
    const child = SizedBox();
    final built = behavior.buildOverscrollIndicator(
      _FakeContext(),
      child,
      const ScrollableDetails.vertical(),
    );
    expect(identical(built, child), isTrue);
  });
}

class _FakeContext extends Fake implements BuildContext {}
