package com.samionyx.quran_app.alarm

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.text.format.DateFormat
import com.samionyx.quran_app.MainActivity
import com.samionyx.quran_app.R
import java.util.Date

/** The ringing alarm's notification, and the one while it is snoozed. */
class AlarmNotifications(private val context: Context, private val texts: AlarmTexts?) {
  private val manager = context.getSystemService(NotificationManager::class.java)

  /**
   * Opens the app over the lock screen, or shows as a banner in use. It stays
   * while the alarm is [playing]; one that could not play can be swiped away.
   */
  fun ringing(playing: Boolean = true): Notification {
    val open = openApp()
    return builder(RINGING_CHANNEL, NotificationManager.IMPORTANCE_HIGH)
        .setContentTitle(texts?.title ?: context.applicationInfo.loadLabel(context.packageManager))
        .setContentText(texts?.body)
        .setCategory(Notification.CATEGORY_ALARM)
        .setOngoing(playing)
        .setAutoCancel(!playing)
        .setContentIntent(open)
        .setFullScreenIntent(open, true)
        .build()
  }

  fun showSnoozed(until: Long) {
    val time = DateFormat.getTimeFormat(context).format(Date(until))
    manager.notify(
        SNOOZED_ID,
        builder(SNOOZED_CHANNEL, NotificationManager.IMPORTANCE_LOW)
            .setContentTitle(texts?.title)
            .setContentText("${texts?.snoozed} $time")
            .setContentIntent(openApp())
            .setAutoCancel(true)
            .build(),
    )
  }

  fun hideSnoozed() = manager.cancel(SNOOZED_ID)

  private fun builder(channel: String, importance: Int): Notification.Builder {
    val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      // The service plays the sound and vibrates, not the notification.
      manager.createNotificationChannel(
          NotificationChannel(channel, texts?.channel ?: "Alarm", importance).apply {
            setSound(null, null)
            enableVibration(false)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
          })
      Notification.Builder(context, channel)
    } else {
      @Suppress("DEPRECATION")
      Notification.Builder(context).setPriority(
          if (importance == NotificationManager.IMPORTANCE_HIGH) Notification.PRIORITY_MAX
          else Notification.PRIORITY_LOW)
    }
    return builder
        .setSmallIcon(R.drawable.ic_stat_recitation)
        .setColor(0xFF1F6650.toInt())
        .setVisibility(Notification.VISIBILITY_PUBLIC)
  }

  private fun openApp(): PendingIntent = PendingIntent.getActivity(
      context,
      0,
      Intent(context, MainActivity::class.java)
          .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
  )

  companion object {
    const val RINGING_ID = 7900
    private const val SNOOZED_ID = 7901
    private const val RINGING_CHANNEL = "fajr_alarm"
    private const val SNOOZED_CHANNEL = "fajr_alarm_snoozed"
  }
}
