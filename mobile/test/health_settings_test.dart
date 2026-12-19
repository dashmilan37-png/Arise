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
}
