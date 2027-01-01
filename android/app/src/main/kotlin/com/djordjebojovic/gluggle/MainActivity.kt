package com.djordjebojovic.gluggle

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val reminders = ReminderChannel(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val updater = MethodChannel(messenger, "gluggle/updater")
        // Each flavor has its own AppUpdater.
        updater.setMethodCallHandler(AppUpdater(this, updater))
        MethodChannel(messenger, "gluggle/reminders").setMethodCallHandler(reminders)
    }

    override fun onResume() {
        super.onResume()
        isVisible = true
    }

    override fun onPause() {
        isVisible = false
        super.onPause()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        reminders.onPermissionResult(requestCode)
    }

    companion object {
        /** No reminder while the player is already here. */
        var isVisible = false
            private set
    }
}
