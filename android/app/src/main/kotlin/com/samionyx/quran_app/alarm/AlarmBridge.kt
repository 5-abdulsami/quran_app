package com.samionyx.quran_app.alarm

import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** The app's side of the alarm (lib/data/alarm/alarm_platform.dart). */
object AlarmBridge {
  private var channel: MethodChannel? = null
  private var preview: AlarmPlayer? = null

  /** Told when the ringing starts and stops. */
  var onRingingChanged: (() -> Unit)? = null

  fun attach(messenger: BinaryMessenger, context: Context) {
    val app = context.applicationContext
    preview?.stop()
    preview = AlarmPlayer(app)
    channel = MethodChannel(messenger, "quran_app/alarm").apply {
      setMethodCallHandler { call, result -> handle(app, call, result) }
    }
  }

  fun ringingChanged(id: Int?) {
    preview?.stop()
    channel?.invokeMethod("ringing", id)
    onRingingChanged?.invoke()
  }

  fun stopPreview() {
    preview?.stop()
  }

  private fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "schedule" -> {
        AlarmStore(context).savePlan(call.arguments as String)
        AlarmScheduler(context).scheduleNext()
        result.success(null)
      }
      "access" -> result.success(access(context))
      "openSettings" -> {
        openSettings(context, call.arguments as String)
        result.success(null)
      }
      "ringing" -> result.success(AlarmService.ringing)
      "turnOff" -> {
        AlarmService.turnOff()
        result.success(null)
      }
      "snooze" -> {
        AlarmService.snooze()
        result.success(null)
      }
      "preview" -> {
        // Never over an alarm that is ringing.
        if (AlarmService.ringing == null) preview?.play(call.arguments as String, rising = false)
        result.success(null)
      }
      "stopPreview" -> {
        stopPreview()
        result.success(null)
      }
      else -> result.notImplemented()
    }
  }

  private fun access(context: Context): Map<String, Boolean> {
    val notifications = context.getSystemService(NotificationManager::class.java)
    val audio = context.getSystemService(AudioManager::class.java)
    return mapOf(
        "notifications" to notifications.areNotificationsEnabled(),
        "exactAlarms" to AlarmScheduler(context).mayBeExact,
        "fullScreen" to
            (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
                notifications.canUseFullScreenIntent()),
        "volume" to (audio.getStreamVolume(AudioManager.STREAM_ALARM) > 0),
        "restrictsLockScreen" to
            (Build.MANUFACTURER.lowercase() in setOf("xiaomi", "redmi", "poco")),
    )
  }

  private fun openSettings(context: Context, need: String) {
    val app = Uri.parse("package:${context.packageName}")
    val details = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, app)
    val intent = when (need) {
      "notifications" ->
          if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
          } else details
      "exactAlarms" ->
          if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, app)
          } else details
      "fullScreen" ->
          if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, app)
          } else details
      "volume" -> Intent(Settings.ACTION_SOUND_SETTINGS)
      // Xiaomi's own page, with "Show on Lock screen".
      "lockScreen" -> Intent("miui.intent.action.APP_PERM_EDITOR")
          .putExtra("extra_pkgname", context.packageName)
      else -> details
    }
    for (candidate in listOf(intent, details)) {
      try {
        context.startActivity(candidate.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        return
      } catch (e: ActivityNotFoundException) {
        continue
      } catch (e: SecurityException) {
        continue
      }
    }
  }
}
