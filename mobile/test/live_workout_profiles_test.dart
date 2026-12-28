import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monarch_protocol/features/live/presentation/live_screen.dart';

void main() {
  testWidgets('movement profiles can be selected without camera access', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      const MaterialApp(home: LiveCameraScreen(mode: LiveCameraMode.workout)),
    );
    expect(find.text('Movement profile'), findsOneWidget);
    expect(find.text('Gentle elbow bend'), findsOneWidget);
    await tester.tap(find.text('Gentle elbow bend'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wall push-up (preview)').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot verify the wall'), findsOneWidget);
    await tester.tap(find.text('Wall push-up (preview)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supported chair rise (preview)').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot verify the chair'), findsOneWidget);
    final start = find.text('Start camera');
    await tester.scrollUntilVisible(start, 180, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(start, findsOneWidget);
    expect(find.text('Stop camera'), findsNothing);
    final interruption = find.text('Last tracking interruption: None in this session');
    await tester.scrollUntilVisible(interruption, 180, scrollable: find.byType(Scrollable).first);
    expect(interruption, findsOneWidget);
  });

  testWidgets('profile and camera controls remain accessible on a small large-text screen', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const LiveCameraScreen(mode: LiveCameraMode.workout),
      ),
    );
    final list = find.byType(Scrollable).first;
    final profile = find.text('Movement profile');
    await tester.scrollUntilVisible(profile, 160, scrollable: list);
    expect(profile, findsOneWidget);
    final start = find.text('Start camera');
    await tester.scrollUntilVisible(start, 160, scrollable: list);
    await tester.pumpAndSettle();
    expect(start, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
