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
