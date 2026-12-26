import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/live/domain/exercise_tracking.dart';
import 'package:monarch_protocol/features/live/domain/movement.dart';

const shoulder = TrackedJoint.shoulder;
const elbow = TrackedJoint.elbow;
const wrist = TrackedJoint.wrist;
const hip = TrackedJoint.hip;
const knee = TrackedJoint.knee;
const ankle = TrackedJoint.ankle;

Landmark2D point(double x, double y, [double likelihood = .98]) =>
    Landmark2D(x, y, likelihood);

// Synthetic geometric fixtures only. Not images or medical form standards.
ExercisePose arm({required bool bent}) => ExercisePose({
  shoulder: point(0, 0),
  elbow: point(0, 5),
  wrist: bent ? point(5, 5) : point(0, 10),
  hip: point(0, 10),
  ankle: point(0, 20),
});

ExercisePose wall({required bool bent}) => ExercisePose({
  shoulder: point(0, 0),
  elbow: point(5, 0),
  wrist: bent ? point(5, 5) : point(10, 0),
  hip: point(0, 10),
  ankle: point(0, 20),
});

ExercisePose chair({required bool bent}) => ExercisePose({
  shoulder: bent ? point(-10, 0) : point(0, -10),
  hip: bent ? point(-10, 10) : point(0, 0),
  knee: point(0, 10),
  ankle: point(0, 20),
});

final partialChair = ExercisePose({
  shoulder: point(-20, 10),
  hip: point(-10, 10),
  knee: point(0, 10),
  ankle: point(0, 20),
});

ExercisePose sample(TrackedExercise exercise, {required bool bent}) =>
    switch (exercise) {
      TrackedExercise.elbowBend => arm(bent: bent),
      TrackedExercise.wallPushUp => wall(bent: bent),
      TrackedExercise.chairRise => chair(bent: bent),
    };

class Fixture {
  Fixture(TrackedExercise exercise) : tracker = ExerciseMotionTracker(exercise);

  final ExerciseMotionTracker tracker;
  Duration at = Duration.zero;

  MotionFeedback frames(
    ExercisePose? pose, {
    int count = 3,
    Duration step = const Duration(milliseconds: 200),
  }) {
    MotionFeedback? feedback;
    for (var i = 0; i < count; i++) {
      at += step;
      feedback = tracker.observe(pose, at);
    }
    return feedback!;
  }

  void start() {
    frames(sample(tracker.exercise, bent: false));
  }

  void end() {
    frames(sample(tracker.exercise, bent: true));
  }
  void cycle() {
    start();
    end();
    start();
  }
}

void main() {
  for (final exercise in TrackedExercise.values) {
    test('${exercise.name}: start-end-start counts exactly once', () {
      final f = Fixture(exercise);
      f.end(); // Starting in the middle cannot count a repetition.
      f.start();
      expect(f.tracker.count, 0);
      f.end();
      f.start();
      expect(f.tracker.count, 1);
      f.frames(sample(exercise, bent: false), count: 12);
      expect(f.tracker.count, 1);
      f.end();
      f.start();
      expect(f.tracker.count, 2);
    });
  }

  test('exercise profiles distinguish selected geometry', () {
    expect(
      evaluateExercise(TrackedExercise.elbowBend, wall(bent: false)).pauseReason,
      PauseReason.geometryMismatch,
    );
    expect(
      evaluateExercise(TrackedExercise.wallPushUp, arm(bent: false)).pauseReason,
      PauseReason.geometryMismatch,
    );
    expect(
      evaluateExercise(TrackedExercise.chairRise, arm(bent: false)).pauseReason,
      PauseReason.missingLandmarks,
    );
  });

  test('chair rise requires both hip and knee movement', () {
    final f = Fixture(TrackedExercise.chairRise);
    expect(
      evaluateExercise(TrackedExercise.chairRise, partialChair).phase,
      PosePhase.transition,
    );
    f.start();
    f.frames(partialChair, count: 8);
    f.start();
    expect(f.tracker.count, 0);
    f.end();
    f.start();
    expect(f.tracker.count, 1);
  });

  test('wall profile pauses when trunk geometry cannot be recognized', () {
    final f = Fixture(TrackedExercise.wallPushUp);
    final mismatched = ExercisePose({
      ...wall(bent: true).joints,
      ankle: point(10, 10),
    });
    f.start();
    f.end();
    final result = f.frames(mismatched);
    expect(result.stage, MotionStage.paused);
    expect(result.pauseReason, PauseReason.geometryMismatch);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('occlusion disarms the partial cycle but preserves past counts', () {
    final f = Fixture(TrackedExercise.elbowBend)..cycle();
    f.start();
    f.end();
    final result = f.frames(null, count: 1);
    expect(result.stage, MotionStage.paused);
    expect(result.pauseReason, PauseReason.missingLandmarks);
    f.start();
    expect(f.tracker.count, 1);
    f.end();
    f.start();
    expect(f.tracker.count, 2);
  });

  test('low likelihood, invalid numbers and zero-length joints pause', () {
    for (final replacement in [
      point(5, 5, .1),
      point(double.nan, 5),
      point(0, 5), // Coincident with elbow.
    ]) {
      final pose = ExercisePose({
        ...arm(bent: true).joints,
        wrist: replacement,
      });
      expect(
        evaluateExercise(TrackedExercise.elbowBend, pose).pauseReason,
        PauseReason.missingLandmarks,
      );
    }
  });

  test('short noisy phase does not count even at high frame rates', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.frames(arm(bent: true), count: 4, step: const Duration(milliseconds: 25));
    f.start();
    expect(f.tracker.count, 0);
  });

  test('one-frame bounce does not qualify as a stable phase', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.frames(arm(bent: true), count: 1);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('camera frame gap cancels a partial repetition', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.end();
    f.at += const Duration(seconds: 2);
    f.start();
    expect(f.tracker.count, 0);
    f.end();
    f.start();
    expect(f.tracker.count, 1);
  });

  test('duplicate or out-of-order capture timestamps cannot advance a cycle', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.end();
    final result = f.tracker.observe(arm(bent: false), f.at);
    expect(result.pauseReason, PauseReason.timing);
    final old = f.tracker.observe(
      arm(bent: true),
      f.at - const Duration(milliseconds: 100),
    );
    expect(old.pauseReason, PauseReason.timing);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('excessively long partial movement expires without punishment', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.end();
    f.frames(arm(bent: true), count: 70);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('stop or lifecycle interruption keeps only completed estimates', () {
    final f = Fixture(TrackedExercise.wallPushUp)..cycle();
    f.start();
    f.end();
    expect(f.tracker.interrupt().count, 1);
    f.start();
    expect(f.tracker.count, 1);
    f.tracker.reset();
    expect(f.tracker.count, 0);
    f.end();
    f.start();
    expect(f.tracker.count, 0);
  });

  test('new movement profile has no carried-over estimate or partial cycle', () {
    final one = Fixture(TrackedExercise.elbowBend)..cycle();
    expect(one.tracker.count, 1);
    final other = Fixture(TrackedExercise.chairRise);
    other.end();
    other.start();
    expect(other.tracker.count, 0);
  });
}
