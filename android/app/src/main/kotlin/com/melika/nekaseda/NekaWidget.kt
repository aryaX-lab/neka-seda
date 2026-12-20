package com.melika.nekaseda

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class NekaWidget : AppWidgetProvider() {
    companion object {
        const val ACTION_PLAY = "com.melika.nekaseda.PLAY"
        const val ACTION_NEXT = "com.melika.nekaseda.NEXT"
        const val ACTION_PREV = "com.melika.nekaseda.PREV"
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateAppWidget(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int) {
        val prefs = HomeWidgetPlugin.getData(context)
        val views = RemoteViews(context.packageName, R.layout.neka_widget)

        val title = prefs.getString("title", "نکا صدا") ?: "نکا صدا"
        val artist = prefs.getString("artist", "") ?: ""
        val isPlaying = prefs.getBoolean("isPlaying", false)

        views.setTextViewText(R.id.widget_title, title)
        views.setTextViewText(R.id.widget_artist, artist)
        views.setImageViewResource(R.id.widget_play_pause, if (isPlaying) R.drawable.ic_pause else R.drawable.ic_play)

        val playIntent = android.content.Intent(context, NekaWidget::class.java).apply { action = ACTION_PLAY }
        val nextIntent = android.content.Intent(context, NekaWidget::class.java).apply { action = ACTION_NEXT }
        val prevIntent = android.content.Intent(context, NekaWidget::class.java).apply { action = ACTION_PREV }

        val playPending = android.app.PendingIntent.getBroadcast(context, 0, playIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE)
        val nextPending = android.app.PendingIntent.getBroadcast(context, 1, nextIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE)
        val prevPending = android.app.PendingIntent.getBroadcast(context, 2, prevIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE)

        views.setOnClickPendingIntent(R.id.widget_play_pause, playPending)
        views.setOnClickPendingIntent(R.id.widget_next, nextPending)
        views.setOnClickPendingIntent(R.id.widget_prev, prevPending)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    override fun onReceive(context: Context, intent: android.content.Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_PLAY -> MediaControl.send(context, ACTION_PLAY)
            ACTION_NEXT -> MediaControl.send(context, ACTION_NEXT)
            ACTION_PREV -> MediaControl.send(context, ACTION_PREV)
        }
    }
}