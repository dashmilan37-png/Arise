import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monarch_protocol/features/live/presentation/live_screen.dart';

void main() {
  testWidgets('manual BMI works without asking for camera access', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      const MaterialApp(home: LiveCameraScreen(mode: LiveCameraMode.body)),
    );
    final list = find.byType(Scrollable).first;
    Future<void> show(Finder target, {double delta = 180}) async {
      await tester.scrollUntilVisible(target, delta, scrollable: list);
      await tester.pumpAndSettle();
    }

    final start = find.text('Start camera');
    await show(start);
    expect(start, findsOneWidget);
    final height = find.widgetWithText(TextField, 'Measured height (cm)');
    final weight = find.widgetWithText(TextField, 'Measured weight (kg)');
    await show(height);
    await tester.enterText(height, '175');
    await show(weight);
    await tester.enterText(weight, '70');
    final calculate = find.text('Calculate BMI');
    await show(calculate);
    await tester.tap(calculate);
    await tester.pumpAndSettle();
    final result = find.textContaining('BMI: 22.9');
    await show(result);
    expect(result, findsOneWidget);
    expect(find.textContaining('calculated, not camera-measured'), findsOneWidget);
    final clear = find.text('Clear measurements');
    await show(clear);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.textContaining('BMI: 22.9'), findsNothing);
    expect(find.text('Enter positive numeric measurements.'), findsOneWidget);
    await show(start, delta: -180);
    expect(start, findsOneWidget);
  });
}
