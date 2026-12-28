package com.tazk.tazk

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** "Habits Only" variant of Widget 1 (PRD section 4, Widget 1 — Varian: Habits Only). */
class TazkHabitsOnlyWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences
  ) {
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_habits_only).apply {
            setOnClickPendingIntent(
                R.id.widget_container,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))

            setTextViewText(
                R.id.widget_header,
                widgetText(context, widgetData, "habits_title", R.string.widget_habits_title))
            setImageViewBitmap(R.id.widget_mascot, widgetImage(context, "mascot/otter-peek"))
            setImageViewBitmap(
                R.id.widget_empty_mascot, widgetImage(context, "mascot/otter-water"))
            bindHabitsToday(context, this, widgetData, widgetId, R.id.widget_habits_empty_text)
            applyHabitsOnlyTheme(context, this, WidgetTheme.isDark(widgetData))
          }
      appWidgetManager.updateAppWidget(widgetId, views)
      appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_habits_list)
    }
  }
}