import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/live/domain/movement.dart';

void main() {
  test('joint angle accepts visible nondegenerate landmarks', () {
    expect(jointAngle(const Landmark2D(1, 0, .95), const Landmark2D(0, 0, .95), const Landmark2D(0, 1, .95)), closeTo(90, .001));
    expect(jointAngle(const Landmark2D(1, 0, .1), const Landmark2D(0, 0, .95), const Landmark2D(0, 1, .95)), isNull);
    expect(jointAngle(const Landmark2D(0, 0, .95), const Landmark2D(0, 0, .95), const Landmark2D(0, 1, .95)), isNull);
  });
  test('counter needs a stable extension, bend, and extension; disarms on uncertainty', () {
    final counter = MovementCounter();
    var t = DateTime(2026, 12, 19);
    void frames(double? value, [int n = 3]) {
      for (var i = 0; i < n; i++) {
        t = t.add(const Duration(milliseconds: 200));
        counter.observe(value, t);
      }
    }
    frames(80); frames(170); expect(counter.count, 0);
    frames(80); frames(null, 1); frames(170); expect(counter.count, 0);
    frames(80); frames(170); expect(counter.count, 1);
    frames(170, 8); expect(counter.count, 1);
    frames(80); t = t.add(const Duration(seconds: 2)); frames(170); expect(counter.count, 1);
  });
  test('BMI arithmetic uses measured inputs only', () {
    expect(calculateBmi(70, 175), closeTo(22.857, .001));
    expect(calculateBmi(null, 175), isNull);
    expect(calculateBmi(70, 0), isNull);
    expect(calculateBmi(double.nan, 175), isNull);
    expect(calculateBmi(70, double.infinity), isNull);
  });
}
