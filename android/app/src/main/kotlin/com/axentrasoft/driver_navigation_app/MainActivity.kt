package com.axentrasoft.driver_navigation_app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.PowerManager
import android.os.StatFs
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Free bytes on the volume holding app-internal storage,
                    // where MapLibre keeps its offline database.
                    "freeBytes" -> try {
                        result.success(StatFs(filesDir.absolutePath).availableBytes)
                    } catch (e: IllegalArgumentException) {
                        result.error("STATFS_FAILED", e.message, null)
                    }
                    // True when Android's battery optimisation will not
                    // throttle the app while the screen is off.
                    "isIgnoringBatteryOptimizations" -> {
                        val pm = getSystemService(POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(packageName))
                    }
                    // Opens the system list where the driver can exempt the
                    // app.
                    "openBatterySettings" -> {
                        result.success(openFirst(
                            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.fromParts("package", packageName, null),
                            ),
                        ))
                    }
                    // Android's own "Let app always run in background?"
                    // prompt. Falls back to the settings list when a phone
                    // does not offer it.
                    "requestIgnoreBatteryOptimizations" -> {
                        result.success(openFirst(
                            Intent(
                                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                Uri.fromParts("package", packageName, null),
                            ),
                            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                        ))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openFirst(vararg intents: Intent): Boolean {
        for (intent in intents) {
            try {
                startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (_: ActivityNotFoundException) {
                // Try the next screen.
            }
        }
        return false
    }

    companion object {
        const val DEVICE_CHANNEL = "driver_nav/device"
    }
}
