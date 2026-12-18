import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/main.dart';
import 'package:monarch_protocol/features/system/presentation/routes.dart';
import 'package:monarch_protocol/features/system/presentation/session.dart';
import 'package:monarch_protocol/features/system/domain/rank.dart';

void main() {
  Future<ProviderContainer> start(WidgetTester t) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MonarchApp(),
      ),
    );
    container.read(routerProvider).go('/');
    await t.pumpAndSettle();
    return container;
  }

  Future<void> press(WidgetTester t, String name) async {
    final item = find.text(name).last;
    await t.ensureVisible(item);
    await t.pumpAndSettle();
    await t.tap(item);
    await t.pumpAndSettle();
  }

  testWidgets('registration through dashboard and promotion', (t) async {
    final c = await start(t);
    for (final name in [
      'Enter System',
      'Create account',
      'Register sample player',
      'Strength',
      'Awaken',
      'View attributes',
      'SS',
    ]) {
      await press(t, name);
    }
    expect(c.read(session).rank, Rank.ss);
    expect(find.text('Rank promotion'), findsOneWidget);
    await press(t, 'Close preview');
    expect(find.text('RANK SS   /   MONARCH'), findsOneWidget);
  });
  testWidgets('all routes fit at 320px and 200% type', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final c = await start(t);
    for (final s in Screen.values) {
      c.read(routerProvider).go(s.path);
      await t.pumpAndSettle();
      expect(find.text(s.title), findsWidgets, reason: s.name);
      expect(t.takeException(), isNull, reason: s.name);
    }
  });
  testWidgets('reduced motion keeps event feedback and recovery counts', (
    t,
  ) async {
    final c = await start(t);
    final router = c.read(routerProvider);
    router.go('/settings');
    await t.pumpAndSettle();
    await press(t, 'Reduce motion');
    expect(
      MediaQuery.disableAnimationsOf(t.element(find.text('Reduce motion'))),
      isTrue,
    );
    for (final (route, action, label) in [
      ('/daily', 'Choose recovery', 'Recovery logged'),
      ('/weekly', 'Add sample check-in', 'Quest complete'),
      ('/rewards', 'Claim cache', 'Reward claimed'),
      ('/penalties', 'Preview penalty', 'Cosmetic penalty'),
    ]) {
      router.go(route);
      await t.pumpAndSettle();
      await press(t, action);
      expect(find.text(label), findsOneWidget);
      await press(t, 'Close preview');
    }
    expect(
      c.read(session).flags,
      containsAll([Flag.daily, Flag.rest, Flag.claimed]),
    );
  });
}
