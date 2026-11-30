package com.group5.nur_companion

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import androidx.core.content.ContextCompat

/**
 * Schedules alarm/azan alerts with AlarmManager and remembers them, so they
 * can be re-armed after a reboot. Snoozed alerts are kept separately from
 * the normal schedule so rescheduling never wipes a pending snooze.
 */
object NativeAlarms {
    const val KIND_ALARM = "alarm"
    const val KIND_AZAN = "azan"
    fun isAzan(kind: String) = kind.startsWith(KIND_AZAN)

    const val EXTRA_ID = "id"
    const val EXTRA_TITLE = "title"
    const val EXTRA_BODY = "body"
    const val EXTRA_KIND = "kind"

    private const val PREFS = "native_alarms"
    private const val KEY = "entries"

    data class Entry(
        val id: Int,
        val timeMillis: Long,
        val title: String,
        val body: String,
        val kind: String,
        val snooze: Boolean,
    )

    private fun load(ctx: Context): MutableList<Entry> {
        val raw = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY, null) ?: return mutableListOf()
        val out = mutableListOf<Entry>()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                out.add(
                    Entry(
                        id = o.getInt("id"),
                        timeMillis = o.getLong("time"),
                        title = o.getString("title"),
                        body = o.getString("body"),
                        kind = o.getString("kind"),
                        snooze = o.optBoolean("snooze", false),
                    )
                )
            }
        } catch (e: Exception) {
            // unreadable data: start fresh
        }
        return out
    }

    private fun save(ctx: Context, list: List<Entry>) {
        val arr = JSONArray()
        for (e in list) {
            arr.put(
                JSONObject()
                    .put("id", e.id)
                    .put("time", e.timeMillis)
                    .put("title", e.title)
                    .put("body", e.body)
                    .put("kind", e.kind)
                    .put("snooze", e.snooze)
            )
        }
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, arr.toString()).commit()
    }

    private fun alarmManager(ctx: Context): AlarmManager =
        ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun pendingIntent(ctx: Context, e: Entry): PendingIntent {
        val intent = Intent(ctx, AlarmReceiver::class.java)
            .putExtra(EXTRA_ID, e.id)
            .putExtra(EXTRA_TITLE, e.title)
            .putExtra(EXTRA_BODY, e.body)
            .putExtra(EXTRA_KIND, e.kind)
        return PendingIntent.getBroadcast(
            ctx, e.id, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun arm(ctx: Context, e: Entry) {
        val am = alarmManager(ctx)
        val pi = pendingIntent(ctx, e)
        val canExact =
            Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()
        try {
            if (canExact) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, e.timeMillis, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, e.timeMillis, pi)
            }
        } catch (ex: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, e.timeMillis, pi)
        }
    }

    private fun disarm(ctx: Context, id: Int) {
        val pi = PendingIntent.getBroadcast(
            ctx, id, Intent(ctx, AlarmReceiver::class.java),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
        )
        if (pi != null) {
            alarmManager(ctx).cancel(pi)
            pi.cancel()
        }
    }

    /** Starts playback immediately (used by the preview button). */
    fun playNow(ctx: Context, e: Entry) {
        val intent = Intent(ctx, AlarmPlayerService::class.java)
            .setAction(AlarmPlayerService.ACTION_PLAY)
            .putExtra(EXTRA_ID, e.id)
            .putExtra(EXTRA_TITLE, e.title)
            .putExtra(EXTRA_BODY, e.body)
            .putExtra(EXTRA_KIND, e.kind)
        ContextCompat.startForegroundService(ctx, intent)
    }

    fun scheduleOne(ctx: Context, e: Entry) {
        if (e.timeMillis <= System.currentTimeMillis()) return
        val list = load(ctx).filter { it.id != e.id }.toMutableList()
        list.add(e)
        arm(ctx, e)
        save(ctx, list)
    }

    fun scheduleSnooze(
        ctx: Context,
        id: Int,
        title: String,
        body: String,
        kind: String,
        minutes: Int,
    ) {
        scheduleOne(
            ctx,
            Entry(id, System.currentTimeMillis() + minutes * 60_000L, title, body, kind, true)
        )
    }

    /** Cancels every pending alert except snoozed ones. */
    fun cancelAll(ctx: Context) {
        val keep = mutableListOf<Entry>()
        for (e in load(ctx)) {
            if (e.snooze) keep.add(e) else disarm(ctx, e.id)
        }
        save(ctx, keep)
    }

    fun onFired(ctx: Context, id: Int) {
        save(ctx, load(ctx).filter { it.id != id })
    }

    /** Re-arms everything still in the future (after a reboot or update). */
    fun rearmAll(ctx: Context) {
        val now = System.currentTimeMillis()
        val keep = load(ctx).filter { it.timeMillis > now }
        for (e in keep) arm(ctx, e)
        save(ctx, keep)
    }
}