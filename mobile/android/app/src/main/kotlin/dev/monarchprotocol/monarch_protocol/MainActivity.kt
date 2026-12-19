package dev.monarchprotocol.monarch_protocol

import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Build
import android.provider.Settings
import android.util.AtomicFile
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterFragmentActivity() {
    private fun tryStartSettings(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    } catch (_: SecurityException) {
        false
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Open Android's own permission-management screen. This is not an
        // authorization result; only an explicit, later foreground read checks
        // the actual grant. No health values cross this channel.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.monarchprotocol/health_access")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openPermissions" -> {
                        // Mirrors Jetpack HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS.
                        // The direct permission-management intent did not open on the
                        // Android 14 test device. Use the supported Health Connect home.
                        val intent = if (Build.VERSION.SDK_INT >= 34) {
                            Intent("android.health.connect.action.HEALTH_HOME_SETTINGS")
                        } else {
                            Intent("androidx.health.ACTION_HEALTH_CONNECT_SETTINGS")
                                .setPackage("com.google.android.apps.healthdata")
                        }
                        result.success(
                            if (tryStartSettings(intent)) "health"
                            else if (tryStartSettings(Intent(Settings.ACTION_SETTINGS))) "system"
                            else "unavailable"
                        )
                    }
                    "openAndroidSettings" -> result.success(
                        if (tryStartSettings(Intent(Settings.ACTION_SETTINGS))) "system" else "unavailable"
                    )
                    else -> result.notImplemented()
                }
            }
        val save = AtomicFile(File(noBackupFilesDir, "monarch-progress.json"))
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.monarchprotocol/progress")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "load" -> result.success(if (save.baseFile.exists() || File(save.baseFile.path + ".bak").exists()) save.readFully().toString(Charsets.UTF_8) else null)
                        "save" -> {
                            val value = call.arguments as? String ?: throw IllegalArgumentException("Invalid save")
                            val stream = save.startWrite()
                            try {
                                stream.write(value.toByteArray(Charsets.UTF_8))
                                save.finishWrite(stream)
                            } catch (e: Exception) {
                                save.failWrite(stream)
                                throw e
                            }
                            result.success(null)
                        }
                        "clear" -> {
                            save.delete()
                            if (save.baseFile.exists() || File(save.baseFile.path + ".bak").exists() || File(save.baseFile.path + ".new").exists()) throw IllegalStateException("Delete failed")
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("progress_io", "Local progress storage failed", null)
                }
            }
    }
}
