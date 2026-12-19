import 'dart:async';

/// Foreground-only authorization and read gate, independent of platform SDKs.
enum HealthReadOutcome { unavailable, denied, interrupted, empty, record, cancelled, timedOut }

enum HealthReadStage { availability, permissionCheck, permissionRequest, foreground, recordRead }

class HealthReadResult<T> {
  const HealthReadResult(this.outcome, [this.value, this.stage]);

  final HealthReadOutcome outcome;
  final T? value;
  final HealthReadStage? stage;
}

/// Some native permission activities return focus without completing their
/// plugin callback. Either event ends the handoff, never grants permission:
/// the caller must still verify the actual grant while in the foreground.
Future<void> waitForPermissionHandoff({
  required Future<void> callback,
  required Future<void> returnedToForeground,
}) => Future.any<void>([callback, returnedToForeground]);

/// An existing read grant must not reopen the OS permission activity. For a
/// new grant, wait for the app to resume and verify the actual grant before
/// invoking a read. A cancelled or backgrounded operation cannot publish data.
Future<HealthReadResult<T>> readAuthorizedHealthRecord<T>({
  required Future<bool> Function() available,
  required Future<bool> Function() hasPermission,
  required Future<void> Function() requestPermission,
  required Future<bool> Function() waitForForeground,
  required bool Function() isForeground,
  required bool Function() isCurrent,
  required Future<T?> Function() readRecord,
  void Function(HealthReadStage)? onStage,
  Duration operationTimeout = const Duration(seconds: 12),
  Duration permissionTimeout = const Duration(seconds: 45),
}) async {
  var stage = HealthReadStage.availability;
  Future<V> bounded<V>(HealthReadStage next, Future<V> Function() operation) {
    stage = next;
    onStage?.call(next);
    return operation().timeout(next == HealthReadStage.permissionRequest ? permissionTimeout : operationTimeout);
  }

  try {
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);

    final supported = await bounded(HealthReadStage.availability, available);
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    if (!supported) return HealthReadResult<T>(HealthReadOutcome.unavailable);
    if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);

    var granted = await bounded(HealthReadStage.permissionCheck, hasPermission);
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
    if (!granted) {
      await bounded(HealthReadStage.permissionRequest, requestPermission);
      if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
      if (!isForeground()) {
        final resumed = await bounded(HealthReadStage.foreground, waitForForeground);
        if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
        if (!resumed || !isForeground()) {
          return HealthReadResult<T>(HealthReadOutcome.interrupted);
        }
      }
      // The OS may return the authorization callback before Flutter resumes.
      // Check the current permission, not just the callback's boolean result.
      granted = await bounded(HealthReadStage.permissionCheck, hasPermission);
      if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    }

    if (!granted) return HealthReadResult<T>(HealthReadOutcome.denied);
    if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
    final record = await bounded(HealthReadStage.recordRead, readRecord);
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
    return HealthReadResult<T>(record == null ? HealthReadOutcome.empty : HealthReadOutcome.record, record);
  } on TimeoutException {
    // Future.timeout cannot cancel a native operation. Never continue this
    // authorization/read chain after a timeout, even if it completes later.
    return HealthReadResult<T>(isCurrent() ? HealthReadOutcome.timedOut : HealthReadOutcome.cancelled, null, stage);
  }
}
