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

ExercisePose uncertainArm({double confidence = .65}) => ExercisePose({
  ...arm(bent: true).joints,
  wrist: point(5, 5, confidence),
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

  test('elbow bend accepts two confident observations with adequate dwell', () {
    final f = Fixture(TrackedExercise.elbowBend);
    const step = Duration(milliseconds: 220);
    final start = f.frames(arm(bent: false), count: 2, step: step);
    expect(start.stage, MotionStage.ready);
    expect(start.phase, PosePhase.start);
    expect(start.confirmedSamples, 2);
    final end = f.frames(arm(bent: true), count: 2, step: step);
    expect(end.stage, MotionStage.returnToStart);
    expect(end.count, 0);
    f.frames(arm(bent: false), count: 2, step: step);
    expect(f.tracker.count, 1);
  });

  test('single short partial landmark dropout can recover a phase', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.frames(arm(bent: true), count: 1);
    final pause = f.frames(uncertainArm(), count: 1);
    expect(pause.stage, MotionStage.paused);
    expect(pause.pauseReason, PauseReason.briefLandmarkDropout);
    expect(pause.count, 0);
    expect(pause.confirmedSamples, 0);
    final resumed = f.frames(arm(bent: true), count: 1);
    expect(resumed.stage, MotionStage.returnToStart);
    expect(resumed.confirmedSamples, 2);
    expect(resumed.count, 0);
    f.start();
    expect(f.tracker.count, 1);
  });

  test('two consecutive uncertain samples cancel the partial cycle', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.end();
    expect(f.frames(uncertainArm(), count: 1).pauseReason,
        PauseReason.briefLandmarkDropout);
    expect(f.frames(uncertainArm(), count: 1).pauseReason,
        PauseReason.missingLandmarks);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('one absent joint can suspend but not supply a phase observation', () {
    final f = Fixture(TrackedExercise.elbowBend);
    final joints = Map<TrackedJoint, Landmark2D>.of(arm(bent: true).joints)
      ..remove(wrist);
    f.start();
    f.frames(arm(bent: true), count: 1);
    final pause = f.frames(ExercisePose(joints), count: 1);
    expect(pause.pauseReason, PauseReason.briefLandmarkDropout);
    expect(pause.count, 0);
    f.start();
    // Only one confident end frame was ever observed; no end phase exists.
    expect(f.tracker.count, 0);
  });

  test('late recovery after partial dropout cancels the partial cycle', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.end();
    f.frames(uncertainArm(), count: 1);
    f.at += const Duration(milliseconds: 300);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('very low confidence and invalid landmarks cannot suspend a cycle', () {
    for (final pose in [uncertainArm(confidence: .2), uncertainArm(confidence: double.nan)]) {
      final f = Fixture(TrackedExercise.elbowBend);
      f.start();
      f.end();
      final pause = f.frames(pose, count: 1);
      expect(pause.pauseReason, PauseReason.missingLandmarks);
      f.start();
      expect(f.tracker.count, 0);
    }
  });

  test('multiple missing landmarks and wrong profile still disarm elbow bend', () {
    final multiple = ExercisePose({shoulder: point(0, 0), elbow: point(0, 5)});
    for (final pose in [multiple, wall(bent: true)]) {
      final f = Fixture(TrackedExercise.elbowBend);
      f.start();
      f.end();
      expect(f.frames(pose, count: 1).stage, MotionStage.paused);
      f.start();
      expect(f.tracker.count, 0);
    }
  });

  test('a hidden movement end never counts and dropout does not create evidence', () {
    final f = Fixture(TrackedExercise.elbowBend);
    f.start();
    f.frames(uncertainArm(), count: 4);
    f.start();
    expect(f.tracker.count, 0);
  });

  test('stop and reset discard suspended elbow evidence', () {
    for (final reset in [false, true]) {
      final f = Fixture(TrackedExercise.elbowBend);
      f.start();
      f.end();
      f.frames(uncertainArm(), count: 1);
      if (reset) {
        f.tracker.reset();
      } else {
        f.tracker.interrupt();
      }
      f.start();
      expect(f.tracker.count, 0);
    }
  });

  test('wall and chair profiles keep three sample phase requirement', () {
    for (final exercise in [TrackedExercise.wallPushUp, TrackedExercise.chairRise]) {
      final f = Fixture(exercise);
      expect(f.tracker.requiredSamples, 3);
      f.start();
      f.frames(sample(exercise, bent: true), count: 2);
      f.start();
      expect(f.tracker.count, 0);
    }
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
