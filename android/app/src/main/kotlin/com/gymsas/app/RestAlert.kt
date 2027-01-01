package com.gymsas.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Aviso del fin del descanso. Con la app a la vista suena desde aquí; al
 * ocultarla se programa una alarma que muestra la notificación.
 */
internal class RestAlert(private val context: Context) {
    private data class Pending(val endsAt: Long, val title: String, val body: String)

    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val notifications = context.getSystemService(NotificationManager::class.java)
    private val audio = context.getSystemService(AudioManager::class.java)
    private var pending: Pending? = null
    private var visible = true
    private var player: MediaPlayer? = null

    fun register(messenger: BinaryMessenger) {
        createChannel(context)
        MethodChannel(messenger, "gymsas/rest_alert").setMethodCallHandler { call, result ->
            when (call.method) {
                "schedule" -> {
                    val endsAt = call.argument<Number>("endsAt")?.toLong()
                    if (endsAt == null) {
                        result.error("invalid_time", "endsAt is required", null)
                    } else {
                        pending = Pending(
                            endsAt,
                            call.argument<String>("title").orEmpty(),
                            call.argument<String>("body").orEmpty(),
                        )
                        if (!visible) setAlarm()
                        result.success(delivery())
                    }
                }
                "cancel" -> {
                    pending = null
                    clear()
                    result.success(null)
                }
                "tick" -> {
                    play(R.raw.rest_tick)
                    result.success(null)
                }
                "play" -> {
                    play(R.raw.rest_finished)
                    vibrate()
                    result.success(null)
                }
                "openSettings" -> {
                    openSettings(call.arguments as? String)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun onVisible() {
        visible = true
        clear()
    }

    fun onHidden() {
        visible = false
        setAlarm()
    }

    private fun delivery(): String = when {
        !notifications.areNotificationsEnabled() || channelBlocked() -> "blocked"
        !canBeExact() -> "delayed"
        else -> "exact"
    }

    private fun channelBlocked() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
        notifications.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE

    private fun canBeExact() =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()

    private fun setAlarm() {
        val rest = pending ?: return
        if (rest.endsAt <= System.currentTimeMillis()) return
        val intent = alarmIntent(rest)
        try {
            if (canBeExact()) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, rest.endsAt, intent)
                return
            }
        } catch (_: SecurityException) {
            // El permiso puede retirarse entre la comprobación y la llamada.
        }
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, rest.endsAt, intent)
    }

    private fun clear() {
        alarms.cancel(alarmIntent(null))
        notifications.cancel(TAG, 0)
    }

    private fun alarmIntent(rest: Pending?): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, RestAlertReceiver::class.java)
            .putExtra("title", rest?.title)
            .putExtra("body", rest?.body),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun play(sound: Int) {
        player?.release()
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        // Baja la música mientras suena, sin detenerla.
        val focus = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                .setAudioAttributes(attributes)
                .build()
                .also { audio.requestAudioFocus(it) }
        } else {
            null
        }
        player = MediaPlayer.create(context, sound, attributes, audio.generateAudioSessionId())
            ?.apply {
                setOnCompletionListener {
                    it.release()
                    if (player === it) player = null
                    if (focus != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        audio.abandonAudioFocusRequest(focus)
                    }
                }
                start()
            }
    }

    @Suppress("DEPRECATION")
    private fun vibrate() {
        val vibrator = context.getSystemService(Vibrator::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(VIBRATION, -1))
        } else {
            vibrator.vibrate(VIBRATION, -1)
        }
    }

    private fun openSettings(reason: String?) {
        val intent = when {
            reason == "delayed" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:${context.packageName}"))
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ->
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            else -> Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:${context.packageName}"),
            )
        }
        context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    companion object {
        const val CHANNEL = "gymsas_rest"
        const val TAG = "gymsas-rest"
        private val VIBRATION = longArrayOf(0, 250, 120, 250, 120, 500)

        fun createChannel(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val channel = NotificationChannel(
                CHANNEL,
                context.getString(R.string.rest_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                setSound(
                    soundUri(context),
                    AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build(),
                )
                enableVibration(true)
                vibrationPattern = VIBRATION
            }
            context.getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }

        fun soundUri(context: Context): Uri =
            Uri.parse("android.resource://${context.packageName}/${R.raw.rest_finished}")

        fun vibration() = VIBRATION
    }
}

class RestAlertReceiver : BroadcastReceiver() {
    @Suppress("DEPRECATION")
    override fun onReceive(context: Context, intent: Intent) {
        RestAlert.createChannel(context)
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, RestAlert.CHANNEL)
        } else {
            Notification.Builder(context)
                .setPriority(Notification.PRIORITY_HIGH)
                .setSound(RestAlert.soundUri(context), AudioManager.STREAM_ALARM)
                .setVibrate(RestAlert.vibration())
        }
        val open = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_MAIN
            addCategory(Intent.CATEGORY_LAUNCHER)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        builder.setSmallIcon(R.drawable.ic_stat_gym_push)
            .setContentTitle(intent.getStringExtra("title"))
            .setContentText(intent.getStringExtra("body"))
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setContentIntent(
                PendingIntent.getActivity(context, 1, open, PendingIntent.FLAG_IMMUTABLE),
            )
        try {
            context.getSystemService(NotificationManager::class.java)
                .notify(RestAlert.TAG, 0, builder.build())
        } catch (_: SecurityException) {
            // Sin permiso de notificaciones no hay aviso que mostrar.
        }
    }
}
