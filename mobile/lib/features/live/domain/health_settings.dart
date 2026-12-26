import 'dart:async';

/// A launch request is not a permission grant or proof that Android displayed
/// another activity. Every record read must still verify its actual permission.
String healthSettingsStatus(String? target) {
  const manual = 'Open Android Settings and search for Health Connect, then App permissions. Choose this Arise preview and grant only the selected record type if you wish. Return to Arise and tap Read latest record.';
  return switch (target) {
    'health' => 'In Health Connect, open App permissions. If that screen did not open, tap Open Android Settings. $manual',
    'system' => 'Search Android Settings for Health Connect. $manual',
    _ => 'Android settings could not be opened automatically. $manual',
  };
}

enum HealthPermissionStatus { granted, denied, unavailable, interrupted, timedOut }

/// Permission-only refresh. Never requests a grant or reads a health record.
Future<HealthPermissionStatus> refreshHealthPermission({
  required Future<bool> Function() available,
  required Future<bool> Function() hasPermission,
  required bool Function() isCurrentForeground,
  Duration timeout = const Duration(seconds: 12),
}) async {
  if (!isCurrentForeground()) return HealthPermissionStatus.interrupted;
  try {
    final supported = await available().timeout(timeout);
    if (!isCurrentForeground()) return HealthPermissionStatus.interrupted;
    if (!supported) return HealthPermissionStatus.unavailable;
    final granted = await hasPermission().timeout(timeout);
    if (!isCurrentForeground()) return HealthPermissionStatus.interrupted;
    return granted ? HealthPermissionStatus.granted : HealthPermissionStatus.denied;
  } on TimeoutException {
    return HealthPermissionStatus.timedOut;
  } catch (_) {
    return isCurrentForeground()
        ? HealthPermissionStatus.unavailable
        : HealthPermissionStatus.interrupted;
  }
}

/// Android may accept an intent without showing its activity. If no departure
/// is observed after a grace period, use the working ordinary settings route.
Future<String?> openHealthSettingsWithFallback({
  required Future<String?> Function() openHealth,
  required Future<String?> Function() openSystem,
  required Future<void> Function() waitForDeparture,
  required bool Function() stillForegroundWithoutDeparture,
}) async {
  final target = await openHealth();
  if (target == 'health') {
    await waitForDeparture();
    if (stillForegroundWithoutDeparture()) return openSystem();
  }
  return target;
}
