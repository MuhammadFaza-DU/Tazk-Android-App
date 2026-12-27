package com.tazk.tazk

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** "Tasks Only" variant of Widget 1 (PRD section 4, Widget 1 — Varian: Tasks Only). */
class TazkTasksOnlyWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences
  ) {
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_tasks_only).apply {
            setOnClickPendingIntent(
                R.id.widget_container,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))

            setTextViewText(
                R.id.widget_header,
                widgetText(context, widgetData, "tasks_title", R.string.widget_tasks_title))
            bindTasksToday(context, this, widgetData, widgetId)
            applyTasksOnlyTheme(context, this, WidgetTheme.isDark(widgetData))
          }
      appWidgetManager.updateAppWidget(widgetId, views)
      appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_tasks_list)
    }
  }
}