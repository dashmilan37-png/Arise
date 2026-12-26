package dev.monarchprotocol.monarch_protocol

import org.junit.Assert.assertEquals
import org.junit.Test

class HealthSettingsNavigationTest {
    @Test fun android14TargetsVerifiedController() {
        val calls = mutableListOf<Pair<String, String?>>()
        assertEquals("health", launchHealthSettings(34) { action, pkg ->
            calls.add(action to pkg)
            true
        })
        assertEquals(listOf("android.health.connect.action.HEALTH_HOME_SETTINGS" to
            "com.google.android.healthconnect.controller"), calls)
    }

    @Test fun genericActionWorksWithoutGoogleController() {
        val calls = mutableListOf<String?>()
        assertEquals("health", launchHealthSettings(35) { _, pkg ->
            calls.add(pkg)
            pkg == null
        })
        assertEquals(listOf("com.google.android.healthconnect.controller", null), calls)
    }

    @Test fun fallsBackToSystemWhenHealthLaunchesFail() {
        val calls = mutableListOf<String>()
        assertEquals("system", launchHealthSettings(34) { action, _ ->
            calls.add(action)
            action == "android.settings.SETTINGS"
        })
        assertEquals(listOf("android.health.connect.action.HEALTH_HOME_SETTINGS",
            "android.health.connect.action.HEALTH_HOME_SETTINGS", "android.settings.SETTINGS"), calls)
    }

    @Test fun earlierAndroidUsesLegacyProvider() {
        assertEquals("health", launchHealthSettings(33) { action, pkg ->
            assertEquals("androidx.health.ACTION_HEALTH_CONNECT_SETTINGS", action)
            assertEquals("com.google.android.apps.healthdata", pkg)
            true
        })
    }

    @Test fun reportsUnavailableWhenAllLaunchesFail() {
        assertEquals("unavailable", launchHealthSettings(34) { _, _ -> false })
    }
}
