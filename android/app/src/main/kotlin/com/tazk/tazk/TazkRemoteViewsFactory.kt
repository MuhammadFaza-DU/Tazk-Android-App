package com.tazk.tazk

import android.content.Context
import android.content.Intent
import android.graphics.Paint
import android.widget.RemoteViews
import android.widget.RemoteViewsService

/**
 * Turns the rows the app pushed into RemoteViews. The launcher calls
 * [onDataSetChanged] right before it rebuilds them, so that is where they are read.
 */
internal class TazkRemoteViewsFactory(private val context: Context, private val list: String) :
    RemoteViewsService.RemoteViewsFactory {

  private val prefs = widgetPrefs(context)
  private var rows = emptyList<WidgetRow>()
  private var day = ""

  /** Keeps the calendar where it is when a row is tapped in any widget. */
  private var calendarDay: String? = null

  override fun onCreate() {}

  override fun onDataSetChanged() {
    val content = WidgetList.read(prefs, list)
    val isMoving = list == WidgetList.CALENDAR && WidgetPending.day != null
    rows = if (isMoving) emptyList() else content?.rows ?: emptyList()
    day = content?.day ?: ""
    calendarDay = WidgetList.read(prefs, WidgetList.CALENDAR)?.day
  }

  override fun onDestroy() {}

  override fun getCount(): Int = rows.size

  override fun getViewAt(position: Int): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.widget_item)
    val row = rows.getOrNull(position) ?: return views
    val done = WidgetPending.ticks[WidgetPending.tickKey(row.isHabit, row.id, day)] ?: false
    val dark = WidgetTheme.isDark(prefs)
    val time = row.time(context)

    views.setTextViewText(R.id.item_text, row.title)
    views.setTextViewText(R.id.item_sub, time)
    views.setTextColor(
        R.id.item_text,
        if (done) WidgetTheme.textMuted(context, dark) else WidgetTheme.text(context, dark))
    views.setTextColor(R.id.item_sub, WidgetTheme.textMuted(context, dark))
    views.setInt(
        R.id.item_text,
        "setPaintFlags",
        Paint.ANTI_ALIAS_FLAG or (if (done) Paint.STRIKE_THRU_TEXT_FLAG else 0))
    // Square for tasks and round for habits, which share one list here.
    views.setImageViewResource(
        R.id.item_check,
        when {
          row.isHabit && done -> R.drawable.ic_round_checked
          row.isHabit -> R.drawable.ic_round_unchecked
          done -> R.drawable.ic_checkbox_checked
          else -> R.drawable.ic_checkbox_unchecked
        })
    views.setInt(
        R.id.item_check,
        "setColorFilter",
        when {
          done -> WidgetTheme.primary(context, dark)
          row.isHabit -> WidgetTheme.soft(context, dark)
          else -> WidgetTheme.label(context, dark)
        })
    views.setInt(R.id.item_check, "setImageAlpha", if (row.isLocked) 90 else 255)

    // Says what a tap does next, not the state the row is in.
    val action =
        when {
          row.isLocked -> null
          done -> widgetText(context, prefs, "mark_undone", R.string.widget_mark_undone)
          else -> widgetText(context, prefs, "mark_done", R.string.widget_mark_done)
        }
    views.setContentDescription(
        R.id.item_root,
        listOfNotNull(row.title, time.ifEmpty { null }, action).joinToString(", "))

    views.setOnClickFillInIntent(
        R.id.item_root, if (row.isLocked) Intent() else tick(row, done = !done))
    return views
  }

  private fun tick(row: WidgetRow, done: Boolean): Intent {
    val kind = if (row.isHabit) "habit" else "task"
    val address = "$kind?id=${row.id}&day=$day&done=${if (done) 1 else 0}"
    return Intent().setData(tapUri(address + (calendarDay?.let { "&calendar=$it" } ?: "")))
  }

  override fun getLoadingView(): RemoteViews =
      RemoteViews(context.packageName, R.layout.widget_item_loading)

  override fun getViewTypeCount(): Int = 1

  /** Tasks and habits number their ids separately. */
  override fun getItemId(position: Int): Long =
      rows.getOrNull(position)?.let { it.id * 2L + if (it.isHabit) 1 else 0 } ?: -1L

  override fun hasStableIds(): Boolean = true
}
