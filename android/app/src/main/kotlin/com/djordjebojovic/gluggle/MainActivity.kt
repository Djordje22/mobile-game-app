package com.djordjebojovic.gluggle

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gluggle/updater")
        // Each flavor has its own AppUpdater.
        channel.setMethodCallHandler(AppUpdater(this, channel))
    }
}
