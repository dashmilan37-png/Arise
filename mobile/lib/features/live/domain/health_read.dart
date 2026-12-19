/// Foreground-only authorization and read gate, independent of platform SDKs.
enum HealthReadOutcome { unavailable, denied, interrupted, empty, record, cancelled }

class HealthReadResult<T> {
  const HealthReadResult(this.outcome, [this.value]);

  final HealthReadOutcome outcome;
  final T? value;
}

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
}) async {
  if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
  if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);

  final supported = await available();
  if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
  if (!supported) return HealthReadResult<T>(HealthReadOutcome.unavailable);
  if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);

  var granted = await hasPermission();
  if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
  if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
  if (!granted) {
    await requestPermission();
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    if (!isForeground()) {
      final resumed = await waitForForeground();
      if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
      if (!resumed || !isForeground()) {
        return HealthReadResult<T>(HealthReadOutcome.interrupted);
      }
    }
    // The OS may return the authorization callback before Flutter resumes.
    // Check the current permission, not just the callback's boolean result.
    granted = await hasPermission();
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
  }

  if (!granted) return HealthReadResult<T>(HealthReadOutcome.denied);
  if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
  final record = await readRecord();
  if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
  if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
  return HealthReadResult<T>(record == null ? HealthReadOutcome.empty : HealthReadOutcome.record, record);
}
