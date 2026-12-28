package com.tazk.tazk

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViewsService

/** Backs the list in a widget with scrollable rows. */
class TazkRemoteViewsService : RemoteViewsService() {

  override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
      TazkRemoteViewsFactory(
          applicationContext, intent.getStringExtra(EXTRA_LIST) ?: WidgetList.TODAY)

  companion object {
    private const val EXTRA_LIST = "tazk_list"

    fun intent(context: Context, widgetId: Int, list: String): Intent {
      val serviceIntent =
          Intent(context, TazkRemoteViewsService::class.java).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
            putExtra(EXTRA_LIST, list)
          }
      // Launchers match collection services by Intent equality; without unique
      // data every widget would share the first widget's factory.
      serviceIntent.data = Uri.parse(serviceIntent.toUri(Intent.URI_INTENT_SCHEME))
      return serviceIntent
    }
  }
}
