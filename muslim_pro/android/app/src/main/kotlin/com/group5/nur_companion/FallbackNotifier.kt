package com.group5.nur_companion

import android.annotation.SuppressLint
import android.content.Context
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/** A plain notification with sound, used if the playback service can't start. */
object FallbackNotifier {
    @SuppressLint("MissingPermission")
    fun show(ctx: Context, id: Int, title: String, body: String, kind: String) {
        val channel =
            if (kind == NativeAlarms.KIND_ALARM) "sound_alarm_v1" else "sound_${kind}_v1"
        val notification = NotificationCompat.Builder(ctx, channel)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setAutoCancel(true)
            .build()
        try {
            NotificationManagerCompat.from(ctx).notify(id, notification)
        } catch (e: SecurityException) {
            // notification permission missing: nothing more we can do
        }
    }
}