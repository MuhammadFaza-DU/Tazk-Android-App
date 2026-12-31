package com.tazk.tazk

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Streak Counter widget (PRD section 4, Widget 2). Read-only — tapping opens
 * the app.
 */
class TazkStreakWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences
  ) {
    refreshIfOutdated(context, widgetData, "tazk_streak_days")
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_streak).apply {
            setOnClickPendingIntent(
                R.id.widget_container,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))

            val days = widgetData.getInt("tazk_streak_days", 0)
            val mascot = if (days > 0) "mascot/otter-flame" else "mascot/otter-sleep"
            setImageViewBitmap(R.id.streak_mascot, widgetImage(context, mascot))

            // PRD gap D2: respect the in-app language, not hardcoded Indonesian.
            val localizedDays = widgetData.getString("tazk_streak_days_text", null)
            if (localizedDays != null) {
                setTextViewText(R.id.streak_days, localizedDays)
            } else {
                setTextViewText(
                    R.id.streak_days,
                    context.resources.getQuantityString(R.plurals.widget_streak_days, days, days))
            }
            val activeText = widgetData.getString("tazk_streak_active_text", null)
            if (activeText != null) {
                setTextViewText(R.id.streak_active, activeText)
            }
            setTextViewText(R.id.streak_rank, widgetData.getString("tazk_streak_rank", "-"))
            applyStreakTheme(context, this, WidgetTheme.isDark(widgetData))
          }
      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }
}
