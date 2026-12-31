package com.tazk.tazk

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/** One week, and what is left on the day chosen in it. */
class TazkCalendarTasksHabitsWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences
  ) {
    refreshIfOutdated(context, widgetData, WidgetList.key(WidgetList.CALENDAR))
    val dark = WidgetTheme.isDark(widgetData)
    val content = WidgetList.read(widgetData, WidgetList.CALENDAR)
    val moving = WidgetPending.day
    val selected = moving ?: content?.day ?: WidgetDays.today()
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_calendar_tasks_habits).apply {
            setInt(R.id.calendar_widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
            setOnClickPendingIntent(R.id.calendar_header, openApp(context))
            setOnClickPendingIntent(R.id.widget_empty, openApp(context))
            setTextColor(R.id.calendar_header, WidgetTheme.primary(context, dark))
            bindArrow(context, R.id.calendar_prev, selected, -7, dark)
            bindArrow(context, R.id.calendar_next, selected, 7, dark)
            setContentDescription(
                R.id.calendar_prev,
                widgetText(context, widgetData, "previous_week", R.string.widget_previous_week))
            setContentDescription(
                R.id.calendar_next,
                widgetText(context, widgetData, "next_week", R.string.widget_next_week))
            bindWeek(context, content, selected, dark)
            bindList(
                context,
                this,
                widgetData,
                widgetId,
                WidgetList.CALENDAR,
                content,
                isMoving = moving != null)
          }
      appWidgetManager.updateAppWidget(widgetId, views)
      appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_list)
    }
  }

  private fun RemoteViews.bindArrow(
      context: Context,
      id: Int,
      from: String,
      days: Long,
      dark: Boolean
  ) {
    setInt(id, "setColorFilter", WidgetTheme.primary(context, dark))
    setOnClickPendingIntent(id, showDay(context, WidgetDays.plus(from, days)))
  }

  private fun RemoteViews.bindWeek(
      context: Context,
      content: WidgetList?,
      selected: String,
      dark: Boolean
  ) {
    val cells =
        content?.json?.optJSONArray("days")?.let { all ->
          List(all.length()) { all.getJSONObject(it) }
        } ?: emptyList()
    val monday = WidgetDays.monday(selected)
    val today = WidgetDays.today()
    CELLS.forEachIndexed { index, cell ->
      val day = WidgetDays.plus(monday, index.toLong())
      // Missing while the calendar moves to another week.
      val known: JSONObject? = cells.firstOrNull { it.optString("day") == day }
      val isSelected = day == selected
      if (isSelected && known != null) {
        val more = content?.json?.optString("overflow").orEmpty()
        val title = known.optString("title")
        setTextViewText(R.id.calendar_header, if (more.isEmpty()) title else "$more · $title")
      }
      setTextViewText(cell.weekday, cells.getOrNull(index)?.optString("weekday") ?: "")
      setTextViewText(cell.number, day.takeLast(2).toInt().toString())
      setContentDescription(cell.root, known?.optString("label") ?: day.takeLast(2))
      setTextColor(
          cell.weekday,
          if (isSelected) WidgetTheme.onPrimary(context, dark)
          else WidgetTheme.textMuted(context, dark))
      setTextColor(
          cell.number,
          if (isSelected) WidgetTheme.onPrimary(context, dark) else WidgetTheme.text(context, dark))
      setViewVisibility(
          cell.dot, if (known?.optBoolean("left") == true) View.VISIBLE else View.INVISIBLE)
      setInt(
          cell.dot,
          "setColorFilter",
          if (isSelected) WidgetTheme.onPrimary(context, dark)
          else WidgetTheme.label(context, dark))
      setInt(
          cell.root,
          "setBackgroundResource",
          when (day) {
            selected -> WidgetTheme.daySelected(dark)
            today -> WidgetTheme.dayToday(dark)
            else -> 0
          })
      setOnClickPendingIntent(cell.root, showDay(context, day))
    }
  }

  private fun showDay(context: Context, day: String): PendingIntent =
      PendingIntent.getBroadcast(
          context,
          0,
          Intent(context, TazkWidgetTapReceiver::class.java)
              .setAction(ACTION_TAP)
              .setData(tapUri("calendar?day=$day")),
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

  private class Cell(val root: Int, val weekday: Int, val number: Int, val dot: Int)

  private companion object {
    val CELLS =
        listOf(
            Cell(R.id.calendar_day_cell_0, R.id.calendar_day_0_dow, R.id.calendar_day_0, R.id.calendar_day_0_dot),
            Cell(R.id.calendar_day_cell_1, R.id.calendar_day_1_dow, R.id.calendar_day_1, R.id.calendar_day_1_dot),
            Cell(R.id.calendar_day_cell_2, R.id.calendar_day_2_dow, R.id.calendar_day_2, R.id.calendar_day_2_dot),
            Cell(R.id.calendar_day_cell_3, R.id.calendar_day_3_dow, R.id.calendar_day_3, R.id.calendar_day_3_dot),
            Cell(R.id.calendar_day_cell_4, R.id.calendar_day_4_dow, R.id.calendar_day_4, R.id.calendar_day_4_dot),
            Cell(R.id.calendar_day_cell_5, R.id.calendar_day_5_dow, R.id.calendar_day_5, R.id.calendar_day_5_dot),
            Cell(R.id.calendar_day_cell_6, R.id.calendar_day_6_dow, R.id.calendar_day_6, R.id.calendar_day_6_dot),
        )
  }
}
