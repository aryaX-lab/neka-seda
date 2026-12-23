package com.example.neka_seda
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
class NekaWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        for (id in ids) {
            val prefs = HomeWidgetPlugin.getData(context)
            val views = RemoteViews(context.packageName, R.layout.neka_widget)
            views.setTextViewText(R.id.widget_title, prefs.getString("title", "نکا صدا"))
            views.setTextViewText(R.id.widget_artist, prefs.getString("artist", ""))
            mgr.updateAppWidget(id, views)
        }
    }
}