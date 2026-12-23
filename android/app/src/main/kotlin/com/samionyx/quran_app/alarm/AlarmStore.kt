package com.samionyx.quran_app.alarm

import android.content.Context
import org.json.JSONException

/**
 * The plan and any snooze. Kept where the phone can read it before it is
 * first unlocked, so an alarm still rings after a restart in the night.
 */
class AlarmStore(context: Context) {
  private val prefs = context.createDeviceProtectedStorageContext()
      .getSharedPreferences("fajr_alarms", Context.MODE_PRIVATE)

  /** Null before the first alarm is made. */
  fun plan(): AlarmPlan? = prefs.getString(PLAN, null)?.let {
    try {
      AlarmPlan.parse(it)
    } catch (e: JSONException) {
      null
    }
  }

  /** Replaces the plan; a snooze goes with its alarm. */
  fun savePlan(json: String) {
    val plan = AlarmPlan.parse(json)
    prefs.edit().putString(PLAN, json).commit()
    snooze?.let { if (plan.find(it.id) == null) snooze = null }
  }

  var snooze: Snooze?
    get() {
      if (!prefs.contains(SNOOZE_AT)) return null
      return Snooze(
          prefs.getInt(SNOOZE_ID, 0),
          prefs.getLong(SNOOZE_AT, 0),
          prefs.getInt(SNOOZE_UNANSWERED, 0),
      )
    }
    set(value) {
      val edit = prefs.edit()
      if (value == null) {
        edit.remove(SNOOZE_ID).remove(SNOOZE_AT).remove(SNOOZE_UNANSWERED)
      } else {
        edit.putInt(SNOOZE_ID, value.id)
            .putLong(SNOOZE_AT, value.at)
            .putInt(SNOOZE_UNANSWERED, value.unanswered)
      }
      edit.commit()
    }

  private companion object {
    const val PLAN = "plan"
    const val SNOOZE_ID = "snooze.id"
    const val SNOOZE_AT = "snooze.at"
    const val SNOOZE_UNANSWERED = "snooze.unanswered"
  }
}
