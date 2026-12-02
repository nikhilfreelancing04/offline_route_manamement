package com.axentrasoft.driver_navigation_app

import android.os.StatFs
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
                    else -> result.notImplemented()
                }
            }
    }

    companion object {
        const val DEVICE_CHANNEL = "driver_nav/device"
    }
}
