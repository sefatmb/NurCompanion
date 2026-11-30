package com.group5.nur_companion

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nur_companion/native_alarms")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "scheduleOne" -> {
                            NativeAlarms.scheduleOne(this, entryFrom(call))
                            result.success(null)
                        }
                        "playNow" -> {
                            NativeAlarms.playNow(this, entryFrom(call))
                            result.success(null)
                        }
                        "cancelAll" -> {
                            NativeAlarms.cancelAll(this)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("native_alarm_error", e.message, null)
                }
            }
    }

    private fun entryFrom(call: MethodCall): NativeAlarms.Entry =
        NativeAlarms.Entry(
            id = call.argument<Int>("id") ?: 0,
            timeMillis = call.argument<Number>("timeMillis")?.toLong() ?: 0L,
            title = call.argument<String>("title") ?: "",
            body = call.argument<String>("body") ?: "",
            kind = call.argument<String>("kind") ?: NativeAlarms.KIND_ALARM,
            snooze = false,
        )
}