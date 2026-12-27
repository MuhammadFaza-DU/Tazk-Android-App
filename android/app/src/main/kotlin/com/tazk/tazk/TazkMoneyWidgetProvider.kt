package com.tazk.tazk

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.IOException
import org.json.JSONException
import org.json.JSONObject

/**
 * Quick-add money widget: an add button and the three most used expense
 * categories. Every tap opens the entry screen, so this widget never writes to
 * the database.
 */
class TazkMoneyWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences
  ) {
    if (appWidgetIds.isEmpty()) return
    val dark = WidgetTheme.isDark(widgetData)
    val content = MoneyWidgetContent.read(widgetData) ?: MoneyWidgetContent.defaults(context, dark)
    val views =
        RemoteViews(context.packageName, R.layout.widget_money).apply {
          setInt(R.id.widget_container, "setBackgroundResource", WidgetTheme.bg(dark))
          setOnClickPendingIntent(
              R.id.widget_container,
              HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
          setTextViewText(R.id.money_title, content.title)
          setTextColor(R.id.money_title, WidgetTheme.text(context, dark))
          setImageViewBitmap(R.id.money_mascot, asset(context, "mascot/otter-peek"))
          removeAllViews(R.id.money_tiles)
          addView(R.id.money_tiles, addTile(context, content, dark))
          content.categories.forEach { addView(R.id.money_tiles, categoryTile(context, it, dark)) }
        }
    appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
  }

  private fun addTile(context: Context, content: MoneyWidgetContent, dark: Boolean): RemoteViews {
    val onPrimary = WidgetTheme.onPrimary(context, dark)
    return tile(context, content.add, content.title, WidgetTheme.primary(context, dark), null)
        .apply {
          setTextColor(R.id.money_tile_name, onPrimary)
          setImageViewResource(R.id.money_tile_icon, R.drawable.ic_widget_add)
          setInt(R.id.money_tile_icon, "setColorFilter", onPrimary)
        }
  }

  private fun categoryTile(
      context: Context,
      category: MoneyWidgetCategory,
      dark: Boolean
  ): RemoteViews =
      tile(context, category.name, category.label, category.tint, category.key).apply {
        setTextColor(R.id.money_tile_name, WidgetTheme.text(context, dark))
        setImageViewBitmap(R.id.money_tile_icon, asset(context, "money/${category.icon}"))
      }

  private fun tile(
      context: Context,
      name: String,
      description: String,
      color: Int,
      categoryKey: String?
  ): RemoteViews =
      RemoteViews(context.packageName, R.layout.widget_money_tile).apply {
        setTextViewText(R.id.money_tile_name, name)
        setContentDescription(R.id.money_tile, description)
        setInt(R.id.money_tile_background, "setColorFilter", color)
        setOnClickPendingIntent(
            R.id.money_tile,
            HomeWidgetLaunchIntent.getActivity(
                context, MainActivity::class.java, entryUri(categoryKey)))
      }

  /** Read by `MoneyWidgetRequest.tryParse` on the Dart side. */
  private fun entryUri(categoryKey: String?): Uri =
      Uri.Builder()
          .scheme("tazk")
          .authority("money")
          .path("new")
          .apply { categoryKey?.let { appendQueryParameter("category", it) } }
          .build()

  /** The app and the widget share one set of images. */
  private fun asset(context: Context, name: String): Bitmap? =
      try {
        context.assets.open("flutter_assets/assets/$name.webp").use(BitmapFactory::decodeStream)
      } catch (e: IOException) {
        Log.e("TazkMoneyWidget", "Missing image $name", e)
        null
      }
}

private class MoneyWidgetCategory(
    val key: String,
    val name: String,
    val label: String,
    val icon: String,
    val tint: Int
)

/** Written by `HomeWidgetService.refreshMoneyWidget`. */
private class MoneyWidgetContent(
    val title: String,
    val add: String,
    val categories: List<MoneyWidgetCategory>
) {
  companion object {
    private const val KEY = "tazk_money_widget"

    fun read(data: SharedPreferences): MoneyWidgetContent? {
      val raw = data.getString(KEY, null) ?: return null
      return try {
        val json = JSONObject(raw)
        val rows = json.getJSONArray("categories")
        MoneyWidgetContent(
            title = json.getString("title"),
            add = json.getString("add"),
            categories =
                List(rows.length()) { index ->
                  val row = rows.getJSONObject(index)
                  MoneyWidgetCategory(
                      key = row.getString("key"),
                      name = row.getString("name"),
                      label = row.getString("label"),
                      icon = row.getString("icon"),
                      tint = row.getLong("tint").toInt())
                })
      } catch (e: JSONException) {
        Log.e("TazkMoneyWidget", "Unreadable widget data", e)
        null
      }
    }

    /**
     * Until the app pushes data for a widget that was just placed. Mirrors
     * `kMoneyWidgetDefaults` on the Dart side.
     */
    fun defaults(context: Context, dark: Boolean): MoneyWidgetContent {
      fun category(key: String, nameRes: Int, tint: Int): MoneyWidgetCategory {
        val name = context.getString(nameRes)
        return MoneyWidgetCategory(
            key,
            name,
            context.getString(R.string.widget_money_add_to, name),
            key,
            WidgetTheme.pick(context, dark, tint))
      }
      return MoneyWidgetContent(
          title = context.getString(R.string.widget_money_title),
          add = context.getString(R.string.widget_money_add),
          categories =
              listOf(
                  category("makan", R.string.widget_money_food, R.color.widget_tint_honey),
                  category("jajan", R.string.widget_money_snacks, R.color.widget_tint_rose),
                  category("transport", R.string.widget_money_transport, R.color.widget_tint_sky)))
    }
  }
}
