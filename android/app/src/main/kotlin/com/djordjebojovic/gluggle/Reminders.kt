package com.djordjebojovic.gluggle

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/**
 * Shows the reminders that the Dart side planned.
 *
 * The plan is a list of times and texts. Only the next one has an alarm. The
 * list is stored, because Android forgets alarms on a reboot.
 */
object Reminders {
    private const val PREFERENCES = "reminders"
    private const val PLAN = "plan"
    private const val CHANNEL_NAME = "channel"
    private const val CHANNEL = "daily"
    private const val NOTIFICATION = 1

    /** A reminder that is later than this, for example after a night without power, is dropped. */
    private const val MAX_DELAY_MS = 4 * 60 * 60 * 1000L

    const val EXTRA_TAPPED = "reminder"

    private fun preferences(context: Context) =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)

    private fun manager(context: Context) =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    /** Replaces the plan. [plan] is a JSON list of {at, title, body}, earliest first. */
    fun replace(context: Context, channelName: String, plan: String) {
        preferences(context).edit()
            .putString(PLAN, plan)
            .putString(CHANNEL_NAME, channelName)
            .apply()
        manager(context).cancel(NOTIFICATION)
        armNext(context)
    }

    /** Shows what is due and sets the alarm for the next one. */
    fun onAlarm(context: Context) {
        val now = System.currentTimeMillis()
        val due = plan(context).lastOrNull { it.getLong("at") <= now }
        if (due != null && now - due.getLong("at") < MAX_DELAY_MS && !MainActivity.isVisible) {
            show(context, due)
        }
        armNext(context)
    }

    fun armNext(context: Context) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, ReminderReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val now = System.currentTimeMillis()
        val next = plan(context).firstOrNull { it.getLong("at") > now }
        if (next == null) {
            alarms.cancel(intent)
        } else {
            // Inexact on purpose: exact alarms need a permission that Google
            // Play grants only to clocks and calendars.
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.getLong("at"), intent)
        }
    }

    private fun plan(context: Context): List<JSONObject> {
        val items = JSONArray(preferences(context).getString(PLAN, null) ?: "[]")
        return List(items.length()) { items.getJSONObject(it) }
    }

    private fun show(context: Context, reminder: JSONObject) {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = preferences(context).getString(CHANNEL_NAME, null) ?: "Gluggle"
            manager(context).createNotificationChannel(
                NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val tap = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(EXTRA_TAPPED, true),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        // Without the player's permission, Android drops this silently.
        manager(context).notify(
            NOTIFICATION,
            builder
                .setSmallIcon(R.drawable.ic_notification)
                .setColor(context.getColor(R.color.notification))
                .setContentTitle(reminder.getString("title"))
                .setContentText(reminder.getString("body"))
                .setContentIntent(tap)
                .setAutoCancel(true)
                .build(),
        )
    }

    fun isAllowed(context: Context): Boolean = manager(context).areNotificationsEnabled()
}

/** Wakes up for the alarm, and after a reboot or an update of the game. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            null -> Reminders.onAlarm(context)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED ->
                Reminders.armNext(context)
        }
    }
}

/** The Dart side of [Reminders]. */
class ReminderChannel(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var permissionResult: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "plan" -> {
                Reminders.replace(activity, call.argument("channel")!!, call.argument("plan")!!)
                result.success(null)
            }
            "isAllowed" -> result.success(Reminders.isAllowed(activity))
            "requestPermission" -> requestPermission(result)
            "takeTap" -> result.success(takeTap())
            else -> result.notImplemented()
        }
    }

    private fun requestPermission(result: MethodChannel.Result) {
        val needsDialog = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        if (!needsDialog || permissionResult != null) {
            result.success(Reminders.isAllowed(activity))
            return
        }
        permissionResult = result
        activity.requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            PERMISSION_REQUEST,
        )
    }

    fun onPermissionResult(requestCode: Int) {
        if (requestCode != PERMISSION_REQUEST) return
        permissionResult?.success(Reminders.isAllowed(activity))
        permissionResult = null
    }

    /** True once after the player opened the game from a reminder. */
    private fun takeTap(): Boolean {
        val intent = activity.intent ?: return false
        val isTapped = intent.getBooleanExtra(Reminders.EXTRA_TAPPED, false) &&
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0
        intent.removeExtra(Reminders.EXTRA_TAPPED)
        return isTapped
    }

    private companion object {
        const val PERMISSION_REQUEST = 7301
    }
}
