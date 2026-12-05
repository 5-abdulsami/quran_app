package com.samionyx.quran_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject

/**
 * The home screen widget: today's Ayah or Hadith of the Day, in Urdu, and a
 * button back to the place last read.
 *
 * The app writes the next days' entries (lib/features/home_widget/
 * home_widget_sync.dart) and asks for a redraw just after each midnight, so
 * the widget turns the page on its own; it picks the entry dated today.
 */
class DailyWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val entry = todaysEntry(widgetData.getString("daily.entries", null))
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.daily_widget)
      if (entry != null) {
        views.setTextViewText(R.id.widget_label, entry.optString("label"))
        views.setTextViewText(R.id.widget_reference, entry.optString("ref"))
        views.setTextViewText(R.id.widget_text, entry.optString("text"))
        views.setViewVisibility(R.id.widget_text, View.VISIBLE)
      } else {
        views.setTextViewText(
            R.id.widget_label, widgetData.getString("empty.text", null) ?: "Quran Urdu")
        views.setTextViewText(R.id.widget_reference, "")
        views.setViewVisibility(R.id.widget_text, View.GONE)
      }

      val title = widgetData.getString("continue.title", null)
      val place = widgetData.getString("continue.place", null)
      views.setTextViewText(
          R.id.widget_continue,
          if (place.isNullOrEmpty()) title ?: "" else "$title · $place",
      )
      views.setViewVisibility(
          R.id.widget_continue, if (title.isNullOrEmpty()) View.GONE else View.VISIBLE)

      // The card opens the app; the button opens the place last read.
      views.setOnClickPendingIntent(
          R.id.widget_root,
          HomeWidgetLaunchIntent.getActivity(
              context, MainActivity::class.java, Uri.parse("quranurdu://home")),
      )
      widgetData.getString("continue.link", null)?.let {
        views.setOnClickPendingIntent(
            R.id.widget_continue,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(it)),
        )
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }

  /** The entry dated today, else the latest one before it, else the first. */
  private fun todaysEntry(json: String?): JSONObject? {
    if (json == null) return null
    val entries = try {
      JSONArray(json)
    } catch (e: Exception) {
      return null
    }
    if (entries.length() == 0) return null
    val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    var best: JSONObject? = null
    for (i in 0 until entries.length()) {
      val entry = entries.optJSONObject(i) ?: continue
      val date = entry.optString("date")
      if (date == today) return entry
      if (date < today) best = entry
    }
    return best ?: entries.optJSONObject(0)
  }
}
