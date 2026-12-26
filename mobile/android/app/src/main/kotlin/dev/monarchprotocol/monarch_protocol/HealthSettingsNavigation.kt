package dev.monarchprotocol.monarch_protocol

// Keep selection independent from Android so routing/fallback can be tested on the JVM.
internal fun launchHealthSettings(
    sdk: Int,
    launch: (action: String, packageName: String?) -> Boolean
): String {
    if (sdk >= 34) {
        // Prefer the controller verified on the Moto G73; allow other Android
        // implementations to resolve the same public action generically.
        val action = "android.health.connect.action.HEALTH_HOME_SETTINGS"
        if (launch(action, "com.google.android.healthconnect.controller") ||
            launch(action, null)) return "health"
    } else if (launch("androidx.health.ACTION_HEALTH_CONNECT_SETTINGS",
                       "com.google.android.apps.healthdata")) {
        return "health"
    }
    return if (launch("android.settings.SETTINGS", null)) "system" else "unavailable"
}
