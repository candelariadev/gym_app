package com.gymsas.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val notificationManager get() = getSystemService(NotificationManager::class.java)
    private val workoutWallpaper by lazy { WorkoutWallpaperExport(this) }
    private val restAlert by lazy { RestAlert(applicationContext) }


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                getString(R.string.push_channel_id),
                getString(R.string.push_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            )
            notificationManager.createNotificationChannel(channel)
        }
    }

    override fun onStart() {
        super.onStart()
        restAlert.onVisible()
    }

    override fun onStop() {
        restAlert.onHidden()
        super.onStop()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        workoutWallpaper.register(flutterEngine.dartExecutor.binaryMessenger)
        restAlert.register(flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gymsas/push_notifications")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "show" -> {
                        val id = call.argument<String>("id")
                        if (id == null || !notificationIdPattern.matches(id)) {
                            result.error("invalid_notification_id", "Invalid notification ID", null)
                        } else {
                            result.success(postNotification(
                                id,
                                call.argument<String>("title"),
                                call.argument<String>("body"),
                                call.argument<String>("messageId"),
                            ))
                        }
                    }
                    "clear" -> {
                        notificationManager.activeNotifications
                            .filter { it.tag?.startsWith(pushTagPrefix) == true }
                            .forEach { notificationManager.cancel(it.tag, it.id) }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Activity result API is used for the Android 9 document picker.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        workoutWallpaper.handleActivityResult(requestCode, resultCode, data)
    }

    @Suppress("DEPRECATION")
    private fun postNotification(
        id: String,
        title: String?,
        body: String?,
        messageId: String?,
    ): Boolean {
        if (!notificationManager.areNotificationsEnabled()) return false
        val channelId = getString(R.string.push_channel_id)
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = notificationManager.getNotificationChannel(channelId) ?: return false
            if (channel.importance == NotificationManager.IMPORTANCE_NONE) return false
            Notification.Builder(this, channelId)
        } else {
            Notification.Builder(this).setPriority(Notification.PRIORITY_HIGH)
                .setDefaults(Notification.DEFAULT_SOUND or Notification.DEFAULT_VIBRATE)
        }
        val contentIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            action = "com.gymsas.app.OPEN_PUSH.$id"
            // Firebase Messaging resuelve la rutina desde la notificación original.
            if (!messageId.isNullOrBlank()) putExtra("google.message_id", messageId)
        }
        builder.setSmallIcon(R.drawable.ic_stat_gym_push)
            .setLargeIcon(Icon.createWithResource(this, R.mipmap.ic_launcher))
            .setContentTitle(title ?: getString(R.string.push_channel_name))
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setOnlyAlertOnce(true)
            .setAutoCancel(true)
            .setContentIntent(PendingIntent.getActivity(
                this,
                0,
                contentIntent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            ))
        if (body != null) {
            builder.setContentText(body).setStyle(Notification.BigTextStyle().bigText(body))
        }
        return try {
            notificationManager.notify(pushTagPrefix + id, 0, builder.build())
            true
        } catch (_: SecurityException) {
            // Android puede revocar el permiso entre la comprobación y notify().
            false
        }
    }

    private companion object {
        const val pushTagPrefix = "gymsas-push-"
        val notificationIdPattern = Regex("[a-zA-Z0-9_-]{1,128}")
    }
}
