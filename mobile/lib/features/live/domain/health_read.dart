import 'dart:async';

/// SDK-independent, foreground-only read gate. Permission management is a
/// separate user action: this function never launches an authorization prompt.
enum HealthReadOutcome { unavailable, denied, interrupted, empty, record, cancelled, timedOut }

enum HealthReadStage { availability, permissionCheck, recordRead }

class HealthReadResult<T> {
  const HealthReadResult(this.outcome, [this.value, this.stage]);

  final HealthReadOutcome outcome;
  final T? value;
  final HealthReadStage? stage;
}

Future<HealthReadResult<T>> readGrantedHealthRecord<T>({
  required Future<bool> Function() available,
  required Future<bool> Function() hasPermission,
  required bool Function() isForeground,
  required bool Function() isCurrent,
  required Future<T?> Function() readRecord,
  void Function(HealthReadStage)? onStage,
  Duration operationTimeout = const Duration(seconds: 12),
}) async {
  var stage = HealthReadStage.availability;
  Future<V> bounded<V>(HealthReadStage next, Future<V> Function() operation) {
    stage = next;
    onStage?.call(next);
    return operation().timeout(operationTimeout);
  }

  HealthReadResult<T>? interruption() {
    if (!isCurrent()) return HealthReadResult<T>(HealthReadOutcome.cancelled);
    if (!isForeground()) return HealthReadResult<T>(HealthReadOutcome.interrupted);
    return null;
  }

  try {
    final initial = interruption();
    if (initial != null) return initial;
    final supported = await bounded(HealthReadStage.availability, available);
    final afterAvailability = interruption();
    if (afterAvailability != null) return afterAvailability;
    if (!supported) return HealthReadResult<T>(HealthReadOutcome.unavailable);

    final granted = await bounded(HealthReadStage.permissionCheck, hasPermission);
    final afterPermission = interruption();
    if (afterPermission != null) return afterPermission;
    if (!granted) return HealthReadResult<T>(HealthReadOutcome.denied);

    final record = await bounded(HealthReadStage.recordRead, readRecord);
    final afterRecord = interruption();
    if (afterRecord != null) return afterRecord;
    return HealthReadResult<T>(record == null ? HealthReadOutcome.empty : HealthReadOutcome.record, record);
  } on TimeoutException {
    // Future.timeout cannot cancel native work. A timed-out chain never
    // publishes a late result or starts another native query.
    return interruption() ?? HealthReadResult<T>(HealthReadOutcome.timedOut, null, stage);
  }
}
