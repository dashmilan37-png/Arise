import 'dart:math' as math;

/// Experimental two-dimensional movement counter, not an assessment of form.
/// Invalid/occluded frames disarm the counter instead of approving a rep.
class Landmark2D {
  const Landmark2D(this.x, this.y, this.confidence);
  final double x, y, confidence;
  bool get visible => x.isFinite && y.isFinite && confidence.isFinite && confidence >= .75;
}

double? jointAngle(Landmark2D a, Landmark2D b, Landmark2D c) {
  if (!a.visible || !b.visible || !c.visible) return null;
  final ux = a.x - b.x, uy = a.y - b.y;
  final vx = c.x - b.x, vy = c.y - b.y;
  final lengths = math.sqrt(ux * ux + uy * uy) * math.sqrt(vx * vx + vy * vy);
  if (!lengths.isFinite || lengths < 1e-6) return null;
  return math.acos(((ux * vx + uy * vy) / lengths).clamp(-1.0, 1.0)) * 180 / math.pi;
}

class MovementCounter {
  MovementCounter({this.extended = 155, this.flexed = 95});
  final double extended, flexed;
  int count = 0;
  int _straightFrames = 0, _bentFrames = 0;
  bool _armed = false, _bent = false;
  DateTime? _last, _bendTime;

  void disarm() {
    _straightFrames = _bentFrames = 0;
    _armed = _bent = false;
    _last = _bendTime = null;
  }

  void reset() { count = 0; disarm(); }

  void observe(double? angle, DateTime time) {
    if (angle == null || !angle.isFinite || angle < 0 || angle > 180) {
      disarm(); return;
    }
    if (_last != null && (time.isBefore(_last!) || time.difference(_last!) > const Duration(milliseconds: 1100))) disarm();
    _last = time;
    if (angle >= extended) {
      _straightFrames++;
      _bentFrames = 0;
      if (_straightFrames >= 3) {
        if (_armed && _bent && _bendTime != null && time.difference(_bendTime!) >= const Duration(milliseconds: 400)) count++;
        _armed = true;
        _bent = false;
      }
    } else if (angle <= flexed) {
      _bentFrames++;
      _straightFrames = 0;
      if (_armed && _bentFrames >= 3 && !_bent) { _bent = true; _bendTime = time; }
    } else {
      _straightFrames = _bentFrames = 0;
    }
  }
}

/// Arithmetic only: measured values supplied by an adult (kg and cm).
/// Never inferred from an image; not a body-fat or diagnostic test.
double? calculateBmi(double? kilograms, double? centimeters) {
  if (kilograms == null || centimeters == null || !kilograms.isFinite || !centimeters.isFinite || kilograms <= 0 || centimeters <= 0) return null;
  final meters = centimeters / 100;
  final result = kilograms / (meters * meters);
  return result.isFinite ? result : null;
}
