package com.djordjebojovic.gluggle

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import androidx.core.content.pm.PackageInfoCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Installs APKs that the Dart side downloaded and verified.
 *
 * The system installer does the actual work. It asks the player to confirm and
 * then offers to open the new version. Android accepts only an APK signed with
 * the same key as the installed one.
 */
class AppUpdater(
    private val activity: Activity,
    @Suppress("unused") private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "directory" -> {
                val directory = File(activity.cacheDir, "updates")
                directory.mkdirs()
                result.success(directory.path)
            }
            "canInstall" -> result.success(canInstall())
            "requestPermission" -> {
                requestPermission()
                result.success(null)
            }
            "install" -> install(File(call.arguments as String), result)
            else -> result.notImplemented()
        }
    }

    private fun canInstall(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            activity.packageManager.canRequestPackageInstalls()

    private fun requestPermission() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        activity.startActivity(
            Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${activity.packageName}"),
            ),
        )
    }

    private fun install(apk: File, result: MethodChannel.Result) {
        if (!isNewerVersionOfThisApp(apk)) {
            result.error("invalid_apk", "Not a newer version of this app", null)
            return
        }
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.updates", apk)
        activity.startActivity(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
        )
        result.success(null)
    }

    /** Refuses anything that would install as a different app or a downgrade. */
    private fun isNewerVersionOfThisApp(apk: File): Boolean {
        val manager = activity.packageManager
        val update = manager.getPackageArchiveInfo(apk.path, 0) ?: return false
        val current = manager.getPackageInfo(activity.packageName, 0)
        return update.packageName == activity.packageName &&
            PackageInfoCompat.getLongVersionCode(update) >
            PackageInfoCompat.getLongVersionCode(current)
    }
}
