package com.tazk.tazk

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.text.format.DateFormat
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.concurrent.ConcurrentHashMap
import org.json.JSONException
import org.json.JSONObject

/** home_widget stores everything here; HomeWidgetPlugin.PREFERENCES is internal. */
internal fun widgetPrefs(context: Context): SharedPreferences =
    context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)

/** One line of a widget: a task or a habit that is still open. */
internal class WidgetRow(json: JSONObject) {
  val isHabit = json.optString("kind") == "habit"
  val id = json.optInt("id", -1)
  val title: String = json.optString("title")
  val isLocked = json.optBoolean("locked")
  private val time = json.optString("time")
  private val time12 = json.optString("time12", time)

  fun time(context: Context): String = if (DateFormat.is24HourFormat(context)) time else time12
}

/** What the app pushed for one list, as `HomeWidgetService._saveList` writes it. */
internal class WidgetList private constructor(val json: JSONObject) {
  /** `20261230`. */
  val day: String = json.optString("day")
  val left: String = json.optString("left")
  val empty: String = json.optString("empty")
  val rows: List<WidgetRow> =
      json.optJSONArray("rows")?.let { all ->
        List(all.length()) { WidgetRow(all.getJSONObject(it)) }
      } ?: emptyList()

  companion object {
    const val TODAY = "today"
    const val TASKS = "tasks"
    const val HABITS = "habits"
    const val CALENDAR = "calendar"

    fun key(name: String) = "tazk_list_$name"

    fun read(data: SharedPreferences, name: String): WidgetList? {
      val raw = data.getString(key(name), null) ?: return null
      return try {
        WidgetList(JSONObject(raw))
      } catch (e: JSONException) {
        Log.e("TazkWidget", "Unreadable list $name", e)
        null
      }
    }
  }
}

/**
 * Taps the app is still working on. Starting it takes a second or two, so the
 * widget shows the result right away and falls back when the app fails. Kept in
 * memory: when the process dies, so does the work.
 */
internal object WidgetPending {
  /** What a row is being changed to, by [tickKey]. */
  val ticks = ConcurrentHashMap<String, Boolean>()

  /** The day the calendar is moving to. */
  @Volatile var day: String? = null

  /** A habit can be open on several days, a task only once. */
  fun tickKey(isHabit: Boolean, id: Int, day: String?) = if (isHabit) "habit:$id:$day" else "task:$id"
}

/** Days as the app writes them: `20261230`. */
internal object WidgetDays {
  private val format = DateTimeFormatter.BASIC_ISO_DATE

  fun today(): String = LocalDate.now().format(format)

  fun plus(day: String, days: Long): String =
      LocalDate.parse(day, format).plusDays(days).format(format)

  fun monday(day: String): String =
      LocalDate.parse(day, format).with(DayOfWeek.MONDAY).format(format)
}

/** A title, how much is left, and the list itself. */
abstract class TazkListWidgetProvider(
    private val list: String,
    private val titleKey: String,
    private val titleFallback: Int,
    private val restingMascot: String,
) : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences
  ) {
    refreshIfOutdated(context, widgetData, WidgetList.key(list))
    val dark = WidgetTheme.isDark(widgetData)
    val content = WidgetList.read(widgetData, list)
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.widget_list).apply {
            setOnClickPendingIntent(R.id.widget_container, openApp(context))
            setImageViewBitmap(R.id.widget_mascot, widgetImage(context, "mascot/otter-peek"))
            setTextViewText(
                R.id.widget_header, widgetText(context, widgetData, titleKey, titleFallback))
            setTextViewText(R.id.widget_left, content?.left ?: "")
            val isLoading = bindList(context, this, widgetData, widgetId, list, content)
            setImageViewBitmap(
                R.id.widget_empty_mascot,
                widgetImage(context, if (isLoading) "mascot/otter-peek" else restingMascot))

            setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
            setTextColor(R.id.widget_header, WidgetTheme.primary(context, dark))
            setTextColor(R.id.widget_left, WidgetTheme.textMuted(context, dark))
          }
      appWidgetManager.updateAppWidget(widgetId, views)
      appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.widget_list)
    }
  }
}

internal fun openApp(context: Context): PendingIntent =
    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)

/**
 * Fills `widget_list` from [TazkRemoteViewsService] and says in `widget_empty`
 * why there is nothing to see. Returns whether that is because it is loading:
 * the launcher also shows the empty view until the list service connects, which
 * takes a while after a restart.
 */
internal fun bindList(
    context: Context,
    views: RemoteViews,
    data: SharedPreferences,
    widgetId: Int,
    name: String,
    content: WidgetList?,
    isMoving: Boolean = false,
): Boolean {
  views.setRemoteAdapter(R.id.widget_list, TazkRemoteViewsService.intent(context, widgetId, name))
  views.setPendingIntentTemplate(R.id.widget_list, rowTemplate(context, widgetId))
  views.setEmptyView(R.id.widget_list, R.id.widget_empty)

  val wasNeverOpened = content == null && data.getInt(KEY_WIDGET_DAY, 0) == 0
  val isLoading = !wasNeverOpened && (isMoving || content == null || content.rows.isNotEmpty())
  views.setViewVisibility(R.id.widget_spinner, if (isLoading) View.VISIBLE else View.GONE)
  views.setTextViewText(
      R.id.widget_empty_text,
      when {
        wasNeverOpened -> context.getString(R.string.widget_open_app)
        isLoading -> widgetText(context, data, "loading", R.string.widget_loading)
        else -> content?.empty ?: ""
      })
  views.setTextColor(
      R.id.widget_empty_text, WidgetTheme.textMuted(context, WidgetTheme.isDark(data)))
  return isLoading
}

/**
 * Every row's fill-in Intent is merged into this one. Rows cannot own a
 * PendingIntent (the host drops it), so a row only brings its `homeWidget://`
 * address. Mutable, or the merge would not be allowed.
 */
private fun rowTemplate(context: Context, widgetId: Int): PendingIntent =
    PendingIntent.getBroadcast(
        context,
        700_000 + widgetId,
        Intent(context, TazkWidgetTapReceiver::class.java).setAction(ACTION_TAP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE)

/** Draws every list again from what is known now. */
internal fun redrawLists(context: Context) {
  val manager = AppWidgetManager.getInstance(context)
  fun ids(provider: Class<*>) = manager.getAppWidgetIds(ComponentName(context, provider))
  for (provider in
      listOf(
          TazkTasksHabitsWidgetProvider::class.java,
          TazkTasksOnlyWidgetProvider::class.java,
          TazkHabitsOnlyWidgetProvider::class.java)) {
    manager.notifyAppWidgetViewDataChanged(ids(provider), R.id.widget_list)
  }
  // Called directly: a broadcast would wait until the app has started.
  val calendars = ids(TazkCalendarTasksHabitsWidgetProvider::class.java)
  if (calendars.isNotEmpty()) {
    TazkCalendarTasksHabitsWidgetProvider()
        .onUpdate(context, manager, calendars, widgetPrefs(context))
  }
}

internal const val ACTION_TAP = "es.antonborri.home_widget.action.BACKGROUND"
internal const val KEY_WIDGET_DAY = "tazk_widget_day"

internal fun tapUri(address: String): Uri = Uri.parse("homeWidget://$address")
