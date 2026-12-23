package com.samionyx.quran_app.alarm

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Starts the ringing when an alarm is due, and sets the next one again after
 * anything that makes the phone forget it or moves it: a restart, an update
 * of the app, a change of clock or time zone, the permission being given.
 */
class AlarmReceiver : BroadcastReceiver() {
  override fun onReceive(context: Context, intent: Intent) {
    if (intent.action == ACTION_RING) {
      val store = AlarmStore(context)
      val id = intent.getIntExtra(EXTRA_ID, 0)
      val now = System.currentTimeMillis()
      // A snooze that is now ringing is over; how often it went unanswered
      // is carried on.
      val snooze = store.snooze?.takeIf { it.id == id && it.at <= now }
      if (snooze != null) store.snooze = null
      AlarmService.start(context, id, snooze?.unanswered ?: 0)
    }
    AlarmScheduler(context).scheduleNext()
  }

  companion object {
    const val ACTION_RING = "com.samionyx.quran_app.alarm.RING"
    const val EXTRA_ID = "id"
  }
}
