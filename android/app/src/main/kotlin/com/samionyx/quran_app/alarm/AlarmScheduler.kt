package com.samionyx.quran_app.alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import com.samionyx.quran_app.MainActivity
import java.time.ZoneId

/**
 * Sets the system alarm for whatever rings next. Only ever one: each time it
 * rings, or anything changes, the next is worked out again.
 */
class AlarmScheduler(private val context: Context) {
  private val manager = context.getSystemService(AlarmManager::class.java)
  private val store = AlarmStore(context)

  /** Whether the phone lets the app ring at an exact time. */
  val mayBeExact: Boolean
    get() = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()

  fun scheduleNext(now: Long = System.currentTimeMillis()) {
    val next = next(now)
    if (next == null) {
      manager.cancel(ringIntent(0))
      return
    }
    val (id, at) = next
    if (mayBeExact) {
      // The phone's own kind of alarm: rings in battery saving too, and
      // shows in the status bar.
      manager.setAlarmClock(AlarmManager.AlarmClockInfo(at, openApp()), ringIntent(id))
    } else {
      // Not allowed yet (the app's alarm screen asks for it): about then.
      manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, ringIntent(id))
    }
  }

  private fun next(now: Long): Pair<Int, Long>? {
    val plan = store.plan() ?: return null
    val zone = ZoneId.systemDefault()
    val rings = plan.alarms.mapNotNull { alarm ->
      plan.nextRing(alarm, now, zone)?.let { alarm.id to it }
    }
    // One missed while the phone was off is rung as soon as it is on, unless
    // that is much later.
    val snoozed = store.snooze
        ?.takeIf { now - it.at < SNOOZE_VALID }
        ?.let { it.id to maxOf(it.at, now) }
    return (rings + listOfNotNull(snoozed)).minByOrNull { it.second }
  }

  private fun ringIntent(id: Int): PendingIntent = PendingIntent.getBroadcast(
      context,
      0,
      Intent(context, AlarmReceiver::class.java)
          .setAction(AlarmReceiver.ACTION_RING)
          .putExtra(AlarmReceiver.EXTRA_ID, id),
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
  )

  private fun openApp(): PendingIntent = PendingIntent.getActivity(
      context,
      0,
      Intent(context, MainActivity::class.java),
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
  )

  private companion object {
    const val SNOOZE_VALID = 30 * 60_000L
  }
}
