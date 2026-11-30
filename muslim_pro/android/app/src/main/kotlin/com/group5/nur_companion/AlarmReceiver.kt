package com.group5.nur_companion

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.content.ContextCompat

/** Wakes up at the alert time and starts the playback service. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(NativeAlarms.EXTRA_ID, 0)
        val title = intent.getStringExtra(NativeAlarms.EXTRA_TITLE) ?: "Prayer"
        val body = intent.getStringExtra(NativeAlarms.EXTRA_BODY) ?: ""
        val kind = intent.getStringExtra(NativeAlarms.EXTRA_KIND) ?: NativeAlarms.KIND_ALARM

        NativeAlarms.onFired(context, id)

        val service = Intent(context, AlarmPlayerService::class.java)
            .setAction(AlarmPlayerService.ACTION_PLAY)
            .putExtra(NativeAlarms.EXTRA_ID, id)
            .putExtra(NativeAlarms.EXTRA_TITLE, title)
            .putExtra(NativeAlarms.EXTRA_BODY, body)
            .putExtra(NativeAlarms.EXTRA_KIND, kind)
        try {
            ContextCompat.startForegroundService(context, service)
        } catch (e: Exception) {
            // Android refused to start the service: show a normal notification
            FallbackNotifier.show(context, id, title, body, kind)
        }
    }
}