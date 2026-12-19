import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/live/domain/health_read.dart';

class _FakeHealth {
  bool supported = true;
  bool granted = false;
  bool foreground = true;
  bool current = true;
  bool backgroundDuringCheck = false;
  bool backgroundDuringRead = false;
  bool cancelDuringRead = false;
  String? record = 'synthetic record';
  final calls = <String>[];

  Future<HealthReadResult<String>> run() => readGrantedHealthRecord<String>(
    available: () async { calls.add('available'); return supported; },
    hasPermission: () async {
      calls.add('hasPermission');
      if (backgroundDuringCheck) foreground = false;
      return granted;
    },
    isForeground: () => foreground,
    isCurrent: () => current,
    readRecord: () async {
      calls.add('readRecord');
      expect(foreground && granted, isTrue);
      if (backgroundDuringRead) foreground = false;
      if (cancelDuringRead) current = false;
      return record;
    },
  );
}

void main() {
  test('already-granted read does not initiate authorization', () async {
    final fake = _FakeHealth()..granted = true;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.record);
    expect(result.value, 'synthetic record');
    expect(fake.calls, ['available', 'hasPermission', 'readRecord']);
  });

  test('first access is denied until a later explicit read after user grants in settings', () async {
    final fake = _FakeHealth();
    final denied = await fake.run();
    expect(denied.outcome, HealthReadOutcome.denied);
    expect(denied.value, isNull);
    expect(fake.calls, ['available', 'hasPermission']);
    fake.granted = true; // User changes access externally; no callback needed.
    expect(fake.calls, ['available', 'hasPermission']);
    final later = await fake.run();
    expect(later.outcome, HealthReadOutcome.record);
    expect(fake.calls, ['available', 'hasPermission', 'available', 'hasPermission', 'readRecord']);
  });

  test('each explicit read rechecks permission and respects revocation', () async {
    final fake = _FakeHealth()..granted = true;
    expect((await fake.run()).outcome, HealthReadOutcome.record);
    fake.granted = false;
    final revoked = await fake.run();
    expect(revoked.outcome, HealthReadOutcome.denied);
    expect(revoked.value, isNull);
    expect(fake.calls.where((c) => c == 'readRecord').length, 1);
  });

  test('empty authorized query is distinct from denied access', () async {
    final fake = _FakeHealth()..granted = true..record = null;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.empty);
    expect(result.value, isNull);
  });

  test('unavailable Health Connect never requests or reads records', () async {
    final fake = _FakeHealth()..supported = false;
    expect((await fake.run()).outcome, HealthReadOutcome.unavailable);
    expect(fake.calls, ['available']);
  });

  test('backgrounded or cancelled operation never starts a read', () async {
    final inactive = _FakeHealth()..foreground = false;
    expect((await inactive.run()).outcome, HealthReadOutcome.interrupted);
    expect(inactive.calls, isEmpty);
    final cancelled = _FakeHealth()..current = false;
    expect((await cancelled.run()).outcome, HealthReadOutcome.cancelled);
    expect(cancelled.calls, isEmpty);
    final interrupted = _FakeHealth()..granted = true..backgroundDuringCheck = true;
    expect((await interrupted.run()).outcome, HealthReadOutcome.interrupted);
    expect(interrupted.calls, isNot(contains('readRecord')));
  });

  test('backgrounding or cancellation discards an in-flight record', () async {
    final backgrounded = _FakeHealth()..granted = true..backgroundDuringRead = true;
    final first = await backgrounded.run();
    expect(first.outcome, HealthReadOutcome.interrupted);
    expect(first.value, isNull);
    final cancelled = _FakeHealth()..granted = true..cancelDuringRead = true;
    final second = await cancelled.run();
    expect(second.outcome, HealthReadOutcome.cancelled);
    expect(second.value, isNull);
  });

  test('pending permission check times out; late grant cannot trigger a query', () async {
    final grant = Completer<bool>();
    var reads = 0;
    final stages = <HealthReadStage>[];
    final result = await readGrantedHealthRecord<String>(
      available: () async => true,
      hasPermission: () => grant.future,
      isForeground: () => true,
      isCurrent: () => true,
      readRecord: () async { reads++; return 'synthetic record'; },
      onStage: stages.add,
      operationTimeout: const Duration(milliseconds: 20),
    );
    expect(result.outcome, HealthReadOutcome.timedOut);
    expect(result.stage, HealthReadStage.permissionCheck);
    expect(stages, [HealthReadStage.availability, HealthReadStage.permissionCheck]);
    grant.complete(true);
    await Future<void>.delayed(Duration.zero);
    expect(reads, 0);
    expect(result.value, isNull);
  });

  test('slow record query times out without publishing late record', () async {
    final lateRecord = Completer<String?>();
    final result = await readGrantedHealthRecord<String>(
      available: () async => true,
      hasPermission: () async => true,
      isForeground: () => true,
      isCurrent: () => true,
      readRecord: () => lateRecord.future,
      operationTimeout: const Duration(milliseconds: 20),
    );
    expect(result.outcome, HealthReadOutcome.timedOut);
    expect(result.stage, HealthReadStage.recordRead);
    lateRecord.complete('synthetic late record');
    await Future<void>.delayed(Duration.zero);
    expect(result.value, isNull);
  });

  test('availability timeout does not query permission or records', () async {
    final availability = Completer<bool>();
    final result = await readGrantedHealthRecord<String>(
      available: () => availability.future,
      hasPermission: () async { fail('Unavailable adapter must not check permission'); },
      isForeground: () => true,
      isCurrent: () => true,
      readRecord: () async { fail('Unavailable adapter must not read'); },
      operationTimeout: const Duration(milliseconds: 20),
    );
    expect(result.outcome, HealthReadOutcome.timedOut);
    expect(result.stage, HealthReadStage.availability);
    availability.complete(true);
    await Future<void>.delayed(Duration.zero);
  });
}
