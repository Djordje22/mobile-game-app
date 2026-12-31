package com.djordjebojovic.gluggle

import android.app.Activity
import com.google.android.play.core.appupdate.AppUpdateInfo
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import com.google.android.play.core.review.ReviewManagerFactory
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Google Play in-app updates, flexible flow: Play downloads in the background,
 * and completing the update restarts the game by itself. Also hosts Play's
 * rating card, the other feature that only works in copies from Play.
 */
class AppUpdater(
    private val activity: Activity,
    private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {
    private val manager = AppUpdateManagerFactory.create(activity.applicationContext)
    private var update: AppUpdateInfo? = null

    private val listener = InstallStateUpdatedListener { state ->
        when (state.installStatus()) {
            InstallStatus.DOWNLOADING -> {
                val total = state.totalBytesToDownload()
                if (total > 0) {
                    channel.invokeMethod("progress", state.bytesDownloaded().toDouble() / total)
                }
            }
            InstallStatus.DOWNLOADED -> channel.invokeMethod("downloaded", null)
            InstallStatus.FAILED, InstallStatus.CANCELED -> channel.invokeMethod("failed", null)
            else -> Unit
        }
    }

    init {
        manager.registerListener(listener)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "playCheck" -> check(result)
            "playDownload" -> download(result)
            "playInstall" -> {
                manager.completeUpdate()
                result.success(null)
            }
            "playReview" -> {
                requestReview()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Play decides whether the rating card really appears, and never tells. */
    private fun requestReview() {
        val reviews = ReviewManagerFactory.create(activity)
        reviews.requestReviewFlow().addOnSuccessListener { info ->
            if (!activity.isFinishing) reviews.launchReviewFlow(activity, info)
        }
    }

    /** Answers "none", "available" or "downloaded". */
    private fun check(result: MethodChannel.Result) {
        manager.appUpdateInfo
            .addOnSuccessListener { info ->
                update = info
                result.success(
                    when {
                        info.installStatus() == InstallStatus.DOWNLOADED -> "downloaded"
                        info.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE &&
                            info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE) -> "available"
                        else -> "none"
                    },
                )
            }
            // Expected on copies that did not come from Play.
            .addOnFailureListener { result.success("none") }
    }

    private fun download(result: MethodChannel.Result) {
        val info = update
        if (info == null) {
            result.error("no_update", "Check for an update first", null)
            return
        }
        // An AppUpdateInfo can start only one update flow.
        update = null
        manager
            .startUpdateFlow(
                info,
                activity,
                AppUpdateOptions.newBuilder(AppUpdateType.FLEXIBLE).build(),
            )
            .addOnSuccessListener { code -> result.success(code == Activity.RESULT_OK) }
            .addOnFailureListener { result.error("play_error", it.message, null) }
    }
}
