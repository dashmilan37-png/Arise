import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monarch_protocol/features/live/presentation/live_screen.dart';

void main() {
  testWidgets('manual BMI works without asking for camera access', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LiveCameraScreen(mode: LiveCameraMode.body)));
    expect(find.text('Start camera'), findsOneWidget);
    final height = find.widgetWithText(TextField, 'Measured height (cm)');
    final weight = find.widgetWithText(TextField, 'Measured weight (kg)');
    await tester.ensureVisible(height);
    await tester.enterText(height, '175');
    await tester.ensureVisible(weight);
    await tester.enterText(weight, '70');
    final calculate = find.text('Calculate BMI');
    await tester.ensureVisible(calculate);
    await tester.tap(calculate);
    await tester.pumpAndSettle();
    expect(find.textContaining('BMI: 22.9 kg/m²'), findsOneWidget);
    expect(find.text('Start camera'), findsOneWidget);
    final clear = find.text('Clear measurements');
    await tester.ensureVisible(clear);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.textContaining('BMI: 22.9'), findsNothing);
  });
}
