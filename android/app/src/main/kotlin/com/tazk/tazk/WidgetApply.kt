package com.tazk.tazk

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.DisplayMetrics
import android.util.Log
import android.widget.RemoteViews
import java.io.IOException

/** Applies the app-theme palette (see [WidgetTheme]) to each widget layout.
 *  Called from every provider's onUpdate and from the RemoteViewsFactory. */

fun applyTasksHabitsTheme(ctx: Context, v: RemoteViews, dark: Boolean) {
  v.setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
  v.setTextColor(R.id.widget_header, WidgetTheme.primary(ctx, dark))
  v.setTextColor(R.id.tasks_label, WidgetTheme.label(ctx, dark))
  v.setTextColor(R.id.habits_label, WidgetTheme.label(ctx, dark))
  v.setInt(R.id.th_col_divider, "setBackgroundColor", WidgetTheme.divider(ctx, dark))
  v.setTextColor(R.id.widget_tasks_empty_view, WidgetTheme.textMuted(ctx, dark))
  v.setTextColor(R.id.widget_habits_empty_view, WidgetTheme.textMuted(ctx, dark))
}

fun applyTasksOnlyTheme(ctx: Context, v: RemoteViews, dark: Boolean) {
  v.setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
  v.setTextColor(R.id.widget_header, WidgetTheme.primary(ctx, dark))
  v.setTextColor(R.id.widget_tasks_empty_text, WidgetTheme.textMuted(ctx, dark))
}

fun applyHabitsOnlyTheme(ctx: Context, v: RemoteViews, dark: Boolean) {
  v.setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
  v.setTextColor(R.id.widget_header, WidgetTheme.primary(ctx, dark))
  v.setTextColor(R.id.widget_habits_empty_text, WidgetTheme.textMuted(ctx, dark))
}

fun applyStreakTheme(ctx: Context, v: RemoteViews, dark: Boolean) {
  v.setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
  v.setTextColor(R.id.streak_days, WidgetTheme.text(ctx, dark))
  v.setTextColor(R.id.streak_active, WidgetTheme.textMuted(ctx, dark))
  v.setTextColor(R.id.streak_rank, WidgetTheme.label(ctx, dark))
}

fun applyCalendarTheme(ctx: Context, v: RemoteViews, dark: Boolean) {
  v.setInt(R.id.calendar_widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
  v.setTextColor(R.id.calendar_header, WidgetTheme.primary(ctx, dark))
  v.setTextColor(R.id.calendar_prev, WidgetTheme.primary(ctx, dark))
  v.setTextColor(R.id.calendar_next, WidgetTheme.primary(ctx, dark))
  v.setTextColor(R.id.cal_tasks_label, WidgetTheme.label(ctx, dark))
  v.setTextColor(R.id.cal_habits_label, WidgetTheme.label(ctx, dark))
  v.setTextColor(R.id.widget_tasks_empty_view, WidgetTheme.textMuted(ctx, dark))
  v.setTextColor(R.id.widget_habits_empty_view, WidgetTheme.textMuted(ctx, dark))
  v.setInt(R.id.cal_col_divider, "setBackgroundColor", WidgetTheme.divider(ctx, dark))
  v.setInt(R.id.calendar_go_to_app, "setBackgroundResource", WidgetTheme.goToApp(dark))
  v.setTextColor(R.id.calendar_go_to_app, WidgetTheme.onPrimary(ctx, dark))
}

/** Text in the language chosen inside Tazk, or the phone's until it is pushed. */
internal fun widgetText(ctx: Context, data: SharedPreferences, key: String, fallback: Int): String =
    data.getString("tazk_widget_$key", null) ?: ctx.getString(fallback)

/** The app and the widgets share one set of images, drawn at three pixels per dp. */
internal fun widgetImage(ctx: Context, name: String): Bitmap? =
    try {
      ctx.assets
          .open("flutter_assets/assets/$name.webp")
          .use(BitmapFactory::decodeStream)
          ?.apply { density = DisplayMetrics.DENSITY_XXHIGH }
    } catch (e: IOException) {
      Log.e("TazkWidget", "Missing image $name", e)
      null
    }
