import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:monarch_protocol/features/live/domain/health_settings.dart';

void main() {
  test('accepted launch explains manual fallback, not permission success', () {
    final message = healthSettingsStatus('health');
    expect(message, contains('If that screen did not open'));
    expect(message, contains('Open Android Settings'));
    expect(message, contains('grant only the selected record type'));
  });

  test('system settings fallback points to Health Connect', () {
    final message = healthSettingsStatus('system');
    expect(message, contains('Search Android Settings for Health Connect'));
    expect(message, contains('Read latest record'));
  });

  test('failed or unknown launch provides manual navigation', () {
    for (final target in [null, 'unavailable', 'unknown']) {
      final message = healthSettingsStatus(target);
      expect(message, contains('could not be opened automatically'));
      expect(message, contains('App permissions'));
    }
  });
  test('accepted health launch with no departure falls back to Android Settings', () async {
    var fallback = 0;
    final result = await openHealthSettingsWithFallback(
      openHealth: () async => 'health',
      openSystem: () async { fallback++; return 'system'; },
      waitForDeparture: () async {},
      stillForegroundWithoutDeparture: () => true,
    );
    expect(result, 'system');
    expect(fallback, 1);
  });

  test('observed departure does not relaunch settings', () async {
    final result = await openHealthSettingsWithFallback(
      openHealth: () async => 'health',
      openSystem: () async { fail('unexpected fallback'); },
      waitForDeparture: () async {},
      stillForegroundWithoutDeparture: () => false,
    );
    expect(result, 'health');
  });

  test('native system fallback is not opened a second time', () async {
    final result = await openHealthSettingsWithFallback(
      openHealth: () async => 'system',
      openSystem: () async { fail('unexpected fallback'); },
      waitForDeparture: () async { fail('unexpected wait'); },
      stillForegroundWithoutDeparture: () => true,
    );
    expect(result, 'system');
  });

  test('status refresh reflects both granting and revoking access', () async {
    var granted = false;
    Future<HealthPermissionStatus> refresh() => refreshHealthPermission(
      available: () async => true,
      hasPermission: () async => granted,
      isCurrentForeground: () => true,
    );
    expect(await refresh(), HealthPermissionStatus.denied);
    granted = true;
    expect(await refresh(), HealthPermissionStatus.granted);
    granted = false;
    expect(await refresh(), HealthPermissionStatus.denied);
  });

  test('backgrounded refresh stops before checking permission', () async {
    var foreground = true;
    expect(await refreshHealthPermission(
      available: () async { foreground = false; return true; },
      hasPermission: () async { fail('background check'); },
      isCurrentForeground: () => foreground,
    ), HealthPermissionStatus.interrupted);
  });

  test('permission-only refresh times out without accepting late grant', () async {
    final grant = Completer<bool>();
    final result = await refreshHealthPermission(
      available: () async => true,
      hasPermission: () => grant.future,
      isCurrentForeground: () => true,
      timeout: const Duration(milliseconds: 20),
    );
    expect(result, HealthPermissionStatus.timedOut);
    grant.complete(true);
  });
}
