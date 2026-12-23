package com.samionyx.quran_app.alarm

import java.time.DayOfWeek
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import org.json.JSONArray
import org.json.JSONObject

/** One alarm, as the app wrote it (lib/domain/alarm/fajr_alarm.dart). */
data class Alarm(
    val id: Int,
    /** After midnight; null when it follows Fajr. */
    val minutes: Int?,
    val days: Set<DayOfWeek>,
    /** For an alarm that rings once. */
    val onceAt: Long?,
    val sound: String,
    /** Minutes, or 0 for no snooze. */
    val snooze: Int,
)

/** The notifications' wording, in the app's language. */
data class AlarmTexts(
    val channel: String,
    val title: String,
    val body: String,
    val snoozed: String,
)

/** Everything the phone needs to ring with the app closed. */
data class AlarmPlan(
    val alarms: List<Alarm>,
    /** Fajr by date, in minutes after midnight: see [LEAP_YEAR]. */
    val fajr: List<Int>,
    val texts: AlarmTexts,
) {
  fun find(id: Int): Alarm? = alarms.firstOrNull { it.id == id }

  /** When [alarm] next rings after [now], in epoch milliseconds. */
  fun nextRing(alarm: Alarm, now: Long, zone: ZoneId): Long? {
    if (alarm.days.isEmpty()) return alarm.onceAt?.takeIf { it > now }
    val today = Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
    // A week and a day: today's time may already have passed.
    for (i in 0L..7L) {
      val day = today.plusDays(i)
      if (day.dayOfWeek !in alarm.days) continue
      val minutes = alarm.minutes ?: fajr.getOrNull(indexOf(day)) ?: return null
      val at = day.atTime(minutes / 60, minutes % 60).atZone(zone)
      val millis = at.toInstant().toEpochMilli()
      if (millis > now) return millis
    }
    return null
  }

  companion object {
    /** Dates are counted as in a leap year, as the app counts them. */
    private const val LEAP_YEAR = 2024

    private fun indexOf(day: LocalDate): Int =
        LocalDate.of(LEAP_YEAR, day.month, day.dayOfMonth).dayOfYear - 1

    fun parse(json: String): AlarmPlan {
      val plan = JSONObject(json)
      val texts = plan.getJSONObject("texts")
      return AlarmPlan(
          alarms = plan.getJSONArray("alarms").let { list ->
            List(list.length()) { parseAlarm(list.getJSONObject(it)) }
          },
          fajr = plan.getJSONArray("fajr").toInts(),
          texts = AlarmTexts(
              channel = texts.getString("channel"),
              title = texts.getString("title"),
              body = texts.getString("body"),
              snoozed = texts.getString("snoozed"),
          ),
      )
    }

    private fun parseAlarm(json: JSONObject) = Alarm(
        id = json.getInt("id"),
        minutes = if (json.isNull("minutes")) null else json.getInt("minutes"),
        days = json.getJSONArray("days").toInts().map(DayOfWeek::of).toSet(),
        onceAt = if (json.isNull("onceAt")) null else json.getLong("onceAt"),
        sound = json.getString("sound"),
        snooze = json.getInt("snooze"),
    )

    private fun JSONArray.toInts() = List(length()) { getInt(it) }
  }
}

/** An alarm put off for some minutes. */
data class Snooze(
    val id: Int,
    val at: Long,
    /** How many times in a row it put itself off, with nobody there. */
    val unanswered: Int,
)
