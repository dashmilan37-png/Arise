import 'movement.dart';

/// User-selected experimental movement profiles, not automatic exercise recognition.
enum TrackedExercise { elbowBend, wallPushUp, chairRise }

enum TrackedJoint { shoulder, elbow, wrist, hip, knee, ankle }

enum PosePhase { start, end, transition, uncertain }

enum PauseReason { missingLandmarks, geometryMismatch, timing, interrupted }

enum MotionStage { paused, findStart, ready, returnToStart, counted }

/// A single side of the pose. No image, identity or persistent record is held.
class ExercisePose {
  ExercisePose(Map<TrackedJoint, Landmark2D> joints)
    : joints = Map.unmodifiable(joints);

  final Map<TrackedJoint, Landmark2D> joints;

  double? angle(TrackedJoint a, TrackedJoint b, TrackedJoint c) {
    final first = joints[a];
    final middle = joints[b];
    final last = joints[c];
    if (first == null || middle == null || last == null) return null;
    return jointAngle(first, middle, last);
  }
}

class PoseEvaluation {
  const PoseEvaluation(
    this.phase, {
    this.primaryAngle,
    this.supportingAngle,
    this.pauseReason,
  });

  final PosePhase phase;
  final double? primaryAngle;
  final double? supportingAngle;
  final PauseReason? pauseReason;
}

/// Angles are experimental image-plane recognition thresholds, NOT clinical
/// form recommendations or minimum exercise ranges. If geometry is uncertain,
/// the session does not count that partial movement. A chair or wall itself
/// cannot be recognized by these joint landmarks.
PoseEvaluation evaluateExercise(TrackedExercise exercise, ExercisePose? pose) {
  const missing = PoseEvaluation(
    PosePhase.uncertain,
    pauseReason: PauseReason.missingLandmarks,
  );
  if (pose == null) return missing;

  const shoulder = TrackedJoint.shoulder;
  const elbow = TrackedJoint.elbow;
  const wrist = TrackedJoint.wrist;
  const hip = TrackedJoint.hip;
  const knee = TrackedJoint.knee;
  const ankle = TrackedJoint.ankle;

  switch (exercise) {
    case TrackedExercise.elbowBend:
      final primary = pose.angle(shoulder, elbow, wrist);
      final support = pose.angle(hip, shoulder, elbow);
      if (primary == null || support == null) return missing;
      // An elbow movement with the upper arm far from the torso is not the
      // selected arm-bend profile; this is a recognition gate, not a form verdict.
      if (support > 55) {
        return PoseEvaluation(
          PosePhase.uncertain,
          primaryAngle: primary,
          supportingAngle: support,
          pauseReason: PauseReason.geometryMismatch,
        );
      }
      return PoseEvaluation(
        primary >= 150
            ? PosePhase.start
            : primary <= 100
            ? PosePhase.end
            : PosePhase.transition,
        primaryAngle: primary,
        supportingAngle: support,
      );

    case TrackedExercise.wallPushUp:
      final primary = pose.angle(shoulder, elbow, wrist);
      final support = pose.angle(shoulder, hip, ankle);
      final arm = pose.angle(hip, shoulder, elbow);
      if (primary == null || support == null || arm == null) return missing;
      // Distinguish the selected wall push-up pattern from a simple elbow bend.
      // This does not detect a wall or determine safe alignment.
      if (support < 145 || arm < 60 || arm > 130) {
        return PoseEvaluation(
          PosePhase.uncertain,
          primaryAngle: primary,
          supportingAngle: support,
          pauseReason: PauseReason.geometryMismatch,
        );
      }
      return PoseEvaluation(
        primary >= 145
            ? PosePhase.start
            : primary <= 105
            ? PosePhase.end
            : PosePhase.transition,
        primaryAngle: primary,
        supportingAngle: support,
      );

    case TrackedExercise.chairRise:
      final primary = pose.angle(hip, knee, ankle);
      final support = pose.angle(shoulder, hip, knee);
      if (primary == null || support == null) return missing;
      final phase = primary >= 150 && support >= 150
          ? PosePhase.start
          : primary <= 115 && support <= 125
          ? PosePhase.end
          : PosePhase.transition;
      return PoseEvaluation(
        phase,
        primaryAngle: primary,
        supportingAngle: support,
      );
  }
}

class MotionFeedback {
  const MotionFeedback({
    required this.count,
    required this.stage,
    this.primaryAngle,
    this.supportingAngle,
    this.pauseReason,
  });

  final int count;
  final MotionStage stage;
  final double? primaryAngle;
  final double? supportingAngle;
  final PauseReason? pauseReason;
}

/// Dwell-based start → end → start tracker for monotonic capture timestamps.
/// Stable observations, not inference completion times, establish a phase.
/// Invalid/occluded/slow or interrupted input cancels only the partial cycle.
/// Completed estimates remain visible and never feed the game reward ledger.
class ExerciseMotionTracker {
  ExerciseMotionTracker(this.exercise);

  final TrackedExercise exercise;
  static const minDwell = Duration(milliseconds: 250);
  static const maxFrameGap = Duration(milliseconds: 1100);
  static const minReturnDuration = Duration(milliseconds: 400);
  static const maxReturnDuration = Duration(seconds: 12);

  int _count = 0;
  int get count => _count;
  bool _armed = false;
  Duration? _bendTime;
  Duration? _last;
  PosePhase? _candidate;
  Duration? _candidateSince;
  int _candidateFrames = 0;

  void _clearCandidate() {
    _candidate = null;
    _candidateSince = null;
    _candidateFrames = 0;
  }

  void _clearPartial() {
    _armed = false;
    _bendTime = null;
    _clearCandidate();
  }

  MotionFeedback interrupt([PauseReason reason = PauseReason.interrupted]) {
    _clearPartial();
    _last = null;
    return MotionFeedback(
      count: _count,
      stage: MotionStage.paused,
      pauseReason: reason,
    );
  }

  void reset() {
    _count = 0;
    interrupt();
  }

  bool _stable(PosePhase phase, Duration at) {
    if (_candidate != phase) {
      _candidate = phase;
      _candidateSince = at;
      _candidateFrames = 1;
      return false;
    }
    _candidateFrames++;
    return _candidateFrames >= 3 && at - _candidateSince! >= minDwell;
  }

  MotionFeedback observe(ExercisePose? pose, Duration at) {
    // Keep the last timestamp on a duplicate/stale sample so subsequent old
    // samples cannot fabricate the beginning of a new cycle.
    final last = _last;
    if (at.isNegative || (last != null && at <= last)) {
      _clearPartial();
      return MotionFeedback(
        count: _count,
        stage: MotionStage.paused,
        pauseReason: PauseReason.timing,
      );
    }
    if (last != null && at - last > maxFrameGap) {
      _clearPartial();
    }
    _last = at;
    final evaluation = evaluateExercise(exercise, pose);
    if (evaluation.phase == PosePhase.uncertain) {
      _clearPartial();
      return MotionFeedback(
        count: _count,
        stage: MotionStage.paused,
        pauseReason: evaluation.pauseReason,
        primaryAngle: evaluation.primaryAngle,
        supportingAngle: evaluation.supportingAngle,
      );
    }
    final bend = _bendTime;
    if (bend != null && at - bend > maxReturnDuration) {
      _clearPartial();
    }

    var counted = false;
    if (evaluation.phase == PosePhase.transition) {
      _clearCandidate();
    } else if (_stable(evaluation.phase, at)) {
      if (evaluation.phase == PosePhase.start) {
        final entered = _bendTime;
        if (_armed && entered != null && at - entered >= minReturnDuration) {
          _count++;
          counted = true;
        }
        _armed = true;
        _bendTime = null;
      } else if (evaluation.phase == PosePhase.end && _armed) {
        _bendTime ??= at;
      }
    }

    final stage = counted
        ? MotionStage.counted
        : !_armed
        ? MotionStage.findStart
        : _bendTime != null
        ? MotionStage.returnToStart
        : MotionStage.ready;
    return MotionFeedback(
      count: _count,
      stage: stage,
      primaryAngle: evaluation.primaryAngle,
      supportingAngle: evaluation.supportingAngle,
    );
  }
}
