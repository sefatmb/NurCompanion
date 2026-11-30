package com.group5.nur_companion

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.app.ServiceCompat
import android.view.View

/**
 * Plays the alarm or azan itself, so the sound keeps going when the
 * notification shade is opened. Shows a notification with a green progress
 * bar and Snooze/Stop buttons. Ends on Stop, Snooze, swipe-away, or when
 * the sound finishes.
 */
class AlarmPlayerService : Service() {

    companion object {
        const val ACTION_PLAY = "com.group5.nur_companion.action.PLAY"
        const val ACTION_STOP = "com.group5.nur_companion.action.STOP"
        const val ACTION_SNOOZE = "com.group5.nur_companion.action.SNOOZE"

        private const val CHANNEL_ID = "alarm_playback_v1"
        private const val NOTIFICATION_ID = 7001
        private const val SNOOZE_MINUTES = 5

        /** An alarm that is never stopped ends by itself after this long. */
        private const val ALARM_MAX_MS = 5 * 60 * 1000L
    }

    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var focusRequest: AudioFocusRequest? = null
    private var startedAt = 0L

    /** True when the sound loops (alarm ringtone): progress = time until the cap. */
    private var loop = false

    private var alertId = 0
    private var title = ""
    private var body = ""
    private var kind = NativeAlarms.KIND_ALARM

    private val notificationManager by lazy {
        getSystemService(NOTIFICATION_SERVICE) as NotificationManager
    }

    private val ticker = object : Runnable {
        override fun run() {
            val mp = player ?: return
            val elapsed = SystemClock.elapsedRealtime() - startedAt
            if (loop && elapsed >= ALARM_MAX_MS) {
                stopEverything()
                return
            }
            val progress = try {
                if (loop) {
                    (elapsed * 1000 / ALARM_MAX_MS).toInt()
                } else {
                    val d = mp.duration
                    if (d > 0) (mp.currentPosition.toLong() * 1000 / d).toInt() else 0
                }
            } catch (e: Exception) {
                0
            }
            notificationManager.notify(
                NOTIFICATION_ID,
                buildNotification(progress.coerceIn(0, 1000))
            )
            handler.postDelayed(this, 1000)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        when (intent.action) {
            ACTION_PLAY -> {
                alertId = intent.getIntExtra(NativeAlarms.EXTRA_ID, 0)
                title = intent.getStringExtra(NativeAlarms.EXTRA_TITLE) ?: "Prayer"
                body = intent.getStringExtra(NativeAlarms.EXTRA_BODY) ?: ""
                kind = intent.getStringExtra(NativeAlarms.EXTRA_KIND) ?: NativeAlarms.KIND_ALARM
                startPlaying()
            }
            ACTION_SNOOZE -> {
                if (kind == NativeAlarms.KIND_ALARM) {
                    NativeAlarms.scheduleSnooze(
                        this, alertId, title, body, kind, SNOOZE_MINUTES
                    )
                }
                stopEverything()
            }
            ACTION_STOP -> stopEverything()
            else -> stopSelf()
        }
        return START_NOT_STICKY
    }

    private fun startPlaying() {
        handler.removeCallbacks(ticker)
        releasePlayer()
        createChannel()

        try {
            ServiceCompat.startForeground(
                this,
                NOTIFICATION_ID,
                buildNotification(0),
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } catch (e: Exception) {
            FallbackNotifier.show(this, alertId, title, body, kind)
            stopSelf()
            return
        }
        
        // Never play a sound the user can't see or stop. If notifications (or
        // this channel) are blocked, the Stop button would be invisible.
        if (!notificationsVisible()) {
            stopEverything()
            return
        }

        startedAt = SystemClock.elapsedRealtime()
        if (!startPlayback()) {
            FallbackNotifier.show(this, alertId, title, body, kind)
            stopEverything()
            return
        }
        handler.postDelayed(ticker, 1000)
    }

    private fun startPlayback(): Boolean {
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(
                if (NativeAlarms.isAzan(kind)) AudioAttributes.CONTENT_TYPE_MUSIC
                else AudioAttributes.CONTENT_TYPE_SONIFICATION
            )
            .build()

        val mp = MediaPlayer()
        try {
            mp.setAudioAttributes(attrs)

            // res/raw/<kind>.mp3 (azan, azan2 ...), looked up by name so the build doesn't depend on it
            val azanRes = if (NativeAlarms.isAzan(kind)) {
                resources.getIdentifier(kind, "raw", packageName)
            } else {
                0
            }

            if (azanRes != 0) {
                loop = false
                resources.openRawResourceFd(azanRes).use {
                    mp.setDataSource(it.fileDescriptor, it.startOffset, it.length)
                }
            } else {
                // alarm, or azan file missing: loop the phone's alarm ringtone
                loop = true
                mp.setDataSource(this, defaultAlarmUri())
                mp.isLooping = true
            }

            mp.setWakeMode(applicationContext, PowerManager.PARTIAL_WAKE_LOCK)
            mp.setOnCompletionListener { stopEverything() }
            mp.setOnErrorListener { _, _, _ ->
                stopEverything()
                true
            }
            mp.prepare()
            requestFocus(attrs)
            mp.start()
            player = mp
            return true
        } catch (e: Exception) {
            try {
                mp.release()
            } catch (ignored: Exception) {
            }
            return false
        }
    }

    private fun defaultAlarmUri(): Uri =
        RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)

    private fun requestFocus(attrs: AudioAttributes) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val am = getSystemService(AUDIO_SERVICE) as AudioManager
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attrs)
                .build()
            focusRequest = request
            am.requestAudioFocus(request)
        }
    }

    private fun abandonFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = focusRequest ?: return
            val am = getSystemService(AUDIO_SERVICE) as AudioManager
            am.abandonAudioFocusRequest(request)
            focusRequest = null
        }
    }

    private fun releasePlayer() {
        val mp = player ?: return
        player = null
        try {
            mp.stop()
        } catch (e: Exception) {
        }
        try {
            mp.release()
        } catch (e: Exception) {
        }
    }

    private fun stopEverything() {
        handler.removeCallbacks(ticker)
        releasePlayer()
        abandonFocus()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        handler.removeCallbacks(ticker)
        releasePlayer()
        abandonFocus()
        super.onDestroy()
    }

    // ---- notification ----

    /**
     * True if the user could actually see (and stop) our notification.
     * False when notifications are off for the app, or this channel is off.
     */
    private fun notificationsVisible(): Boolean {
        if (!NotificationManagerCompat.from(this).areNotificationsEnabled()) {
            return false
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = notificationManager.getNotificationChannel(CHANNEL_ID)
            if (channel != null &&
                channel.importance == NotificationManager.IMPORTANCE_NONE
            ) {
                return false
            }
        }
        return true
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Alarm and azan playback",
                NotificationManager.IMPORTANCE_HIGH
            )
            channel.description = "Shown while an alarm or azan is playing"
            channel.setSound(null, null) // the service plays the audio itself
            channel.enableVibration(false)
            channel.setShowBadge(false)
            channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun fillViews(views: RemoteViews, progress: Int, stop: PendingIntent) {
        views.setTextViewText(R.id.notif_title, title)
        views.setTextViewText(R.id.notif_text, body)
        views.setProgressBar(R.id.notif_progress, 1000, progress, false)
        views.setOnClickPendingIntent(R.id.notif_stop, stop)

        if (kind == NativeAlarms.KIND_ALARM) {
            views.setViewVisibility(R.id.notif_snooze, View.VISIBLE)
            views.setOnClickPendingIntent(
                R.id.notif_snooze,
                servicePendingIntent(ACTION_SNOOZE, 2)
            )
        } else {
            views.setViewVisibility(R.id.notif_snooze, View.GONE)
        }
    }

    private fun buildNotification(progress: Int): Notification {
        val stop = servicePendingIntent(ACTION_STOP, 1)

        // Compact layout (always visible) and expanded layout (down arrow),
        // both with the progress bar and the same Snooze/Stop buttons.
        val compact = RemoteViews(packageName, R.layout.alarm_notification)
        val expanded = RemoteViews(packageName, R.layout.alarm_notification_big)
        fillViews(compact, progress, stop)
        fillViews(expanded, progress, stop)

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setColor(Color.parseColor("#2E7D32"))
            .setContentTitle(title)
            .setContentText(body)
            .setCustomContentView(compact)
            .setCustomBigContentView(expanded)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setDeleteIntent(stop) // swiping the notification away stops everything

        launchPendingIntent()?.let { builder.setContentIntent(it) }
        return builder.build()
    }

    private fun servicePendingIntent(action: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, AlarmPlayerService::class.java).setAction(action)
        return PendingIntent.getService(
            this, requestCode, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun launchPendingIntent(): PendingIntent? {
        val launch = packageManager.getLaunchIntentForPackage(packageName) ?: return null
        return PendingIntent.getActivity(
            this, 0, launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}