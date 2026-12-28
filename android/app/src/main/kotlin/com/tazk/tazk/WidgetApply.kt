package com.tazk.tazk

import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.DisplayMetrics
import android.util.Log
import android.widget.RemoteViews
import java.io.IOException

/** Applies the app-theme palette, see [WidgetTheme]. */
fun applyStreakTheme(ctx: Context, v: RemoteViews, dark: Boolean) {
  v.setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
  v.setTextColor(R.id.streak_days, WidgetTheme.text(ctx, dark))
  v.setTextColor(R.id.streak_active, WidgetTheme.textMuted(ctx, dark))
  v.setTextColor(R.id.streak_rank, WidgetTheme.label(ctx, dark))
}

/**
 * Asks the app for fresh data when the widget holds another day's (the phone was
 * off, or the midnight alarm was held back) or none at all under [key] (it was
 * just placed, or the app was just updated). A restart updates every widget at
 * once, so the first one asks for all of them.
 */
internal fun refreshIfOutdated(ctx: Context, data: SharedPreferences, key: String) {
  val pushed = data.getInt(KEY_WIDGET_DAY, 0)
  if (pushed == 0 || (pushed.toString() == WidgetDays.today() && data.contains(key))) return
  removeOldRows(data)

  val prefs = ctx.getSharedPreferences(TazkWidgetTapReceiver.PREFS, Context.MODE_PRIVATE)
  val now = System.currentTimeMillis()
  val sinceAsked = now - prefs.getLong(KEY_REFRESH_ASKED, 0L)
  if (sinceAsked in 0 until REFRESH_INTERVAL_MS) return
  prefs.edit().putLong(KEY_REFRESH_ASKED, now).apply()
  ctx.sendBroadcast(
      Intent(ctx, TazkWidgetTapReceiver::class.java).setData(tapUri("refresh")))
}

/** Up to 2.6.0 every row had keys of its own, and the titles would stay forever. */
private fun removeOldRows(data: SharedPreferences) {
  val old = data.all.keys.filter { OLD_ROWS.containsMatchIn(it) }
  if (old.isEmpty()) return
  data.edit().apply { old.forEach(::remove) }.apply()
}

private val OLD_ROWS = Regex("^tazk_(calendar|tasks?|habits?)_")
private const val KEY_REFRESH_ASKED = "refresh_asked_at"
private const val REFRESH_INTERVAL_MS = 15_000L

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
