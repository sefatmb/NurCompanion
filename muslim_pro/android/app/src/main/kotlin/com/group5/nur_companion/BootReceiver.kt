package com.group5.nur_companion

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Re-arms saved alarms after a reboot, app update, or permission change. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        NativeAlarms.rearmAll(context)
    }
}