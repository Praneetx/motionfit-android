package io.github.praneetx.motionfit.services

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log

import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.utils.FormatUtils

/**
 * Creates the notification channels and posts local reminder notifications.
 * Nothing here uses a remote/cloud notification service - notifications are
 * generated entirely on the device.
 */
object NotificationHelper {

    const val CHANNEL_ID = "activity_reminders"
    const val NOTIFICATION_ID = 1001

    /** Separate low-importance channel for the optional automatic tracker. */
    const val TRACKING_CHANNEL_ID = "automatic_step_tracking"
    const val TRACKING_NOTIFICATION_ID = 1002

    private const val TAG = "NotificationHelper"

    /** Creates the notification channel (safe to call repeatedly). */
    @JvmStatic
    fun ensureChannel(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager?
            ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.notification_channel_name),
            NotificationManager.IMPORTANCE_DEFAULT,
        )
        channel.description = context.getString(R.string.notification_channel_desc)
        manager.createNotificationChannel(channel)
    }

    /** Shows the daily activity reminder (or a test notification). */
    @JvmStatic
    fun showReminder(context: Context, isTest: Boolean): Boolean {
        ensureChannel(context)

        val openApp = Intent(context, MainActivity::class.java)
        openApp.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        val contentIntent = PendingIntent.getActivity(
            context,
            0,
            openApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val title = context.getString(
            if (isTest) R.string.notification_test_title else R.string.notification_title
        )
        val text = context.getString(
            if (isTest) R.string.notification_test_text else R.string.notification_text
        )

        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setContentIntent(contentIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)

        val managerCompat = NotificationManagerCompat.from(context)
        if (!managerCompat.areNotificationsEnabled()) {
            Log.w(TAG, "Notifications are disabled; reminder not shown.")
            return false
        }
        return try {
            managerCompat.notify(NOTIFICATION_ID, builder.build())
            true
        } catch (e: SecurityException) {
            // Happens when POST_NOTIFICATIONS was not granted on Android 13+.
            Log.w(TAG, "Missing notification permission", e)
            false
        }
    }

    /** Creates the low-importance automatic-tracking channel. */
    @JvmStatic
    fun ensureTrackingChannel(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager?
            ?: return
        val channel = NotificationChannel(
            TRACKING_CHANNEL_ID,
            context.getString(R.string.tracking_notification_channel_name),
            NotificationManager.IMPORTANCE_LOW,
        )
        channel.description = context.getString(R.string.tracking_notification_channel_desc)
        channel.setSound(null, null)
        channel.enableVibration(false)
        channel.setShowBadge(false)
        channel.lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        manager.createNotificationChannel(channel)
    }

    /**
     * True only when a persistent tracking notification can actually be seen.
     * A permission denial or a channel the user blocked both count as blocked.
     */
    @JvmStatic
    fun areTrackingNotificationsEnabled(context: Context): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        val managerCompat = NotificationManagerCompat.from(context)
        if (!managerCompat.areNotificationsEnabled()) {
            return false
        }
        ensureTrackingChannel(context)
        val channel = managerCompat.getNotificationChannel(TRACKING_CHANNEL_ID)
        return channel == null || channel.importance != NotificationManager.IMPORTANCE_NONE
    }

    /**
     * Builds the persistent tracking notification with a generic public version
     * so the lock screen never shows step values.
     */
    @JvmStatic
    fun buildTrackingNotification(context: Context): Notification {
        ensureTrackingChannel(context)

        val openApp = Intent(context, MainActivity::class.java)
        openApp.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        val contentIntent = PendingIntent.getActivity(
            context,
            0,
            openApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val publicVersion = NotificationCompat.Builder(context, TRACKING_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.tracking_notification_public_title))
            .setContentText(context.getString(R.string.tracking_notification_public_text))
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setSilent(true)
            .setShowWhen(false)
            .build()

        return NotificationCompat.Builder(context, TRACKING_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.tracking_notification_title))
            .setContentText(context.getString(R.string.tracking_notification_text))
            .setStyle(
                NotificationCompat.BigTextStyle().bigText(
                    context.getString(R.string.tracking_notification_text)
                )
            )
            .setContentIntent(contentIntent)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setShowWhen(false)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    /**
     * Builds the persistent Running notification. Pause/resume are service
     * actions. Stop is not a silent finish: it opens the Running screen's
     * confirmation, so a run cannot be saved by a single notification tap.
     */
    @JvmStatic
    fun buildRunningNotification(
        context: Context,
        durationMs: Long,
        stepCount: Int?,
        paused: Boolean,
    ): Notification {
        ensureTrackingChannel(context)

        val openApp = Intent(context, MainActivity::class.java)
        openApp.flags = Intent.FLAG_ACTIVITY_NEW_TASK or
            Intent.FLAG_ACTIVITY_CLEAR_TOP or
            Intent.FLAG_ACTIVITY_SINGLE_TOP
        openApp.putExtra(MainActivity.EXTRA_OPEN_RUN, true)
        val contentIntent = PendingIntent.getActivity(
            context,
            10,
            openApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val toggleIntent = Intent(context, ActivityTrackingService::class.java)
        toggleIntent.action = if (paused) {
            ActivityTrackingService.ACTION_RESUME_RUN
        } else {
            ActivityTrackingService.ACTION_PAUSE_RUN
        }
        val togglePendingIntent = PendingIntent.getService(
            context,
            if (paused) 201 else 202,
            toggleIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val stopIntent = Intent(context, MainActivity::class.java)
        stopIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or
            Intent.FLAG_ACTIVITY_CLEAR_TOP or
            Intent.FLAG_ACTIVITY_SINGLE_TOP
        stopIntent.putExtra(MainActivity.EXTRA_OPEN_RUN, true)
        stopIntent.putExtra(MainActivity.EXTRA_CONFIRM_STOP, true)
        val stopPendingIntent = PendingIntent.getActivity(
            context,
            203,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val clock = FormatUtils.clockText(durationMs)
        val metrics = if (stepCount == null) {
            context.getString(R.string.running_notification_steps_unknown, clock)
        } else {
            context.getString(
                R.string.running_notification_metrics,
                clock,
                FormatUtils.intText(stepCount),
            )
        }
        val text = if (paused) {
            context.getString(R.string.running_notification_paused_text, metrics)
        } else {
            metrics
        }

        val publicVersion = NotificationCompat.Builder(context, TRACKING_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.tracking_notification_public_title))
            .setContentText(context.getString(R.string.tracking_notification_public_text))
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setSilent(true)
            .setShowWhen(false)
            .build()

        return NotificationCompat.Builder(context, TRACKING_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(
                context.getString(
                    if (paused) {
                        R.string.running_notification_title_paused
                    } else {
                        R.string.running_notification_title
                    }
                )
            )
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setContentIntent(contentIntent)
            .addAction(
                if (paused) R.drawable.ic_play else R.drawable.ic_pause,
                context.getString(
                    if (paused) R.string.action_resume_run else R.string.action_pause_run
                ),
                togglePendingIntent,
            )
            .addAction(
                R.drawable.ic_delete,
                context.getString(R.string.action_stop_run),
                stopPendingIntent,
            )
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setShowWhen(false)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }
}
