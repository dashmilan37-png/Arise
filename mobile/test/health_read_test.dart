import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/live/domain/health_read.dart';

class _FakeHealth {
  bool supported = true;
  bool granted = false;
  bool foreground = true;
  bool current = true;
  bool grantOnRequest = true;
  bool resumeAfterRequest = true;
  bool backgroundDuringRead = false;
  bool cancelDuringRead = false;
  String? record = 'synthetic record';
  final calls = <String>[];

  Future<HealthReadResult<String>> run() => readAuthorizedHealthRecord<String>(
    available: () async {
      calls.add('available');
      return supported;
    },
    hasPermission: () async {
      calls.add('hasPermission');
      return granted;
    },
    requestPermission: () async {
      calls.add('requestPermission');
      foreground = false; // Native permission activity temporarily owns focus.
      granted = grantOnRequest;
    },
    waitForForeground: () async {
      calls.add('waitForForeground');
      foreground = resumeAfterRequest;
      return foreground;
    },
    isForeground: () => foreground,
    isCurrent: () => current,
    readRecord: () async {
      calls.add('readRecord');
      expect(foreground, isTrue);
      expect(granted, isTrue);
      if (backgroundDuringRead) foreground = false;
      if (cancelDuringRead) current = false;
      return record;
    },
  );
}

void main() {
  test('existing grant does not reopen permission activity', () async {
    final fake = _FakeHealth()..granted = true;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.record);
    expect(result.value, 'synthetic record');
    expect(fake.calls, ['available', 'hasPermission', 'readRecord']);
  });

  test('new grant waits for foreground and rechecks actual permission', () async {
    final fake = _FakeHealth();
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.record);
    expect(fake.calls, ['available', 'hasPermission', 'requestPermission', 'waitForForeground', 'hasPermission', 'readRecord']);
  });

  test('denied permission does not read a record', () async {
    final fake = _FakeHealth()..grantOnRequest = false;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.denied);
    expect(result.value, isNull);
    expect(fake.calls, isNot(contains('readRecord')));
  });

  test('permission handoff timeout does not read in the background', () async {
    final fake = _FakeHealth()..resumeAfterRequest = false;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.interrupted);
    expect(fake.calls, isNot(contains('readRecord')));
  });

  test('an empty authorized query is distinct from a denied grant', () async {
    final fake = _FakeHealth()..granted = true..record = null;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.empty);
    expect(result.value, isNull);
  });

  test('unsupported Health Connect never requests permission', () async {
    final fake = _FakeHealth()..supported = false;
    final result = await fake.run();
    expect(result.outcome, HealthReadOutcome.unavailable);
    expect(fake.calls, ['available']);
  });

  test('backgrounding or cancelling discards an in-flight result', () async {
    final backgrounded = _FakeHealth()..granted = true..backgroundDuringRead = true;
    final first = await backgrounded.run();
    expect(first.outcome, HealthReadOutcome.interrupted);
    expect(first.value, isNull);
    final cancelled = _FakeHealth()..granted = true..cancelDuringRead = true;
    final second = await cancelled.run();
    expect(second.outcome, HealthReadOutcome.cancelled);
    expect(second.value, isNull);
  });
}
