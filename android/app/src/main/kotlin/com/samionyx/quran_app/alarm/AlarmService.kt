package com.samionyx.quran_app.alarm

import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator

/**
 * The alarm ringing: sound, vibration and a full-screen notification, until
 * the app says the task is done, it is snoozed, or nobody has answered for
 * [UNANSWERED_AFTER]. It rings on with the app swiped away.
 */
class AlarmService : Service() {
  private lateinit var player: AlarmPlayer
  private lateinit var store: AlarmStore
  private lateinit var vibrator: Vibrator
  private var wakeLock: PowerManager.WakeLock? = null
  private val handler = Handler(Looper.getMainLooper())
  private var alarm: Alarm? = null
  private var unanswered = 0

  override fun onBind(intent: Intent?): IBinder? = null

  override fun onCreate() {
    super.onCreate()
    player = AlarmPlayer(this)
    store = AlarmStore(this)
    @Suppress("DEPRECATION") // VibratorManager needs Android 12.
    vibrator = getSystemService(VIBRATOR_SERVICE) as Vibrator
  }

  override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
    val plan = store.plan()
    val notifications = AlarmNotifications(this, plan?.texts)
    // Always first: Android stops an app whose service does not.
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      startForeground(
          AlarmNotifications.RINGING_ID,
          notifications.ringing(),
          ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
      )
    } else {
      startForeground(AlarmNotifications.RINGING_ID, notifications.ringing())
    }
    notifications.hideSnoozed()

    // A second alarm while one rings: they are one.
    if (alarm != null) return START_REDELIVER_INTENT
    val due = plan?.find(intent?.getIntExtra(AlarmReceiver.EXTRA_ID, 0) ?: 0)
    if (due == null) {
      stopSelf()
      return START_NOT_STICKY
    }
    alarm = due
    unanswered = intent?.getIntExtra(EXTRA_UNANSWERED, 0) ?: 0
    current = this
    wakeLock = getSystemService(PowerManager::class.java)
        .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "quran_app:alarm")
        .apply { acquire(UNANSWERED_AFTER + 60_000) }
    player.play(due.sound, rising = true)
    vibrate()
    handler.postDelayed(::giveUp, UNANSWERED_AFTER)
    AlarmBridge.ringingChanged(due.id)
    return START_REDELIVER_INTENT
  }

  @Suppress("DEPRECATION")
  private fun vibrate() {
    val pattern = longArrayOf(0, 600, 900)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      vibrator.vibrate(VibrationEffect.createWaveform(pattern, 0), ALARM_ATTRIBUTES)
    } else {
      vibrator.vibrate(pattern, 0, ALARM_ATTRIBUTES)
    }
  }

  /** Nobody answered: again after the snooze, a few times, then no more. */
  private fun giveUp() {
    if (unanswered < MAX_UNANSWERED) snooze(unanswered + 1) else finish()
  }

  /** Puts the alarm off; ends it when it has no snooze. */
  private fun snooze(unanswered: Int = 0) {
    val ringing = alarm
    if (ringing != null && ringing.snooze > 0) {
      val at = System.currentTimeMillis() + ringing.snooze * 60_000L
      store.snooze = Snooze(ringing.id, at, unanswered)
      AlarmScheduler(this).scheduleNext()
      AlarmNotifications(this, store.plan()?.texts).showSnoozed(at)
    }
    finish()
  }

  private fun finish() {
    stopForeground(STOP_FOREGROUND_REMOVE)
    stopSelf()
  }

  override fun onDestroy() {
    handler.removeCallbacksAndMessages(null)
    player.stop()
    vibrator.cancel()
    wakeLock?.let { if (it.isHeld) it.release() }
    if (current === this) {
      current = null
      AlarmBridge.ringingChanged(null)
    }
    super.onDestroy()
  }

  companion object {
    private const val EXTRA_UNANSWERED = "unanswered"
    private const val UNANSWERED_AFTER = 10 * 60_000L
    private const val MAX_UNANSWERED = 3
    private val ALARM_ATTRIBUTES = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ALARM)
        .build()

    private var current: AlarmService? = null

    /** The alarm ringing now, or null. */
    val ringing: Int?
      get() = current?.alarm?.id

    fun start(context: Context, id: Int, unanswered: Int) {
      val intent = Intent(context, AlarmService::class.java)
          .putExtra(AlarmReceiver.EXTRA_ID, id)
          .putExtra(EXTRA_UNANSWERED, unanswered)
      try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
          context.startForegroundService(intent)
        } else {
          context.startService(intent)
        }
      } catch (e: IllegalStateException) {
        // Only without the exact-alarm permission: Android then refuses to
        // start a service from the background. A notification is what is left.
        val texts = AlarmStore(context).plan()?.texts
        context.getSystemService(NotificationManager::class.java)
            .notify(
                AlarmNotifications.RINGING_ID,
                AlarmNotifications(context, texts).ringing(playing = false),
            )
      }
    }

    fun turnOff() {
      current?.finish()
    }

    fun snooze() {
      current?.snooze()
    }
  }
}
