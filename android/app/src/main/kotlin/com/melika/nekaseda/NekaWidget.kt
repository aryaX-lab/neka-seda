package com.melika.nekaseda

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class NekaWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        ids.forEach { update(context, mgr, it) }
    }
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val a = intent.action ?: return
        if (a == ACTION_PLAY || a == ACTION_NEXT || a == ACTION_PREV) {
            MediaControl.send(context, a)
            updateAll(context)
        }
    }
    companion object {
        const val ACTION_PLAY = "com.melika.nekaseda.PLAY"
        const val ACTION_NEXT = "com.melika.nekaseda.NEXT"
        const val ACTION_PREV = "com.melika.nekaseda.PREV"
        fun updateAll(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, NekaWidget::class.java))
            ids.forEach { update(context, mgr, it) }
        }
        private fun pi(context: Context, action: String): PendingIntent {
            val i = Intent(context, NekaWidget::class.java).setAction(action)
            return PendingIntent.getBroadcast(context, action.hashCode(), i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }
        private fun update(context: Context, mgr: AppWidgetManager, id: Int) {
            val p = context.getSharedPreferences("neka_bridge", Context.MODE_PRIVATE)
            val v = RemoteViews(context.packageName, R.layout.widget_neka)
            v.setTextViewText(R.id.w_title, p.getString("title", "نکا صدا"))
            v.setTextViewText(R.id.w_artist, p.getString("artist", ""))
            v.setImageViewResource(R.id.w_play, if (p.getBoolean("playing", false)) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play)
            v.setOnClickPendingIntent(R.id.w_play, pi(context, ACTION_PLAY))
            v.setOnClickPendingIntent(R.id.w_next, pi(context, ACTION_NEXT))
            v.setOnClickPendingIntent(R.id.w_prev, pi(context, ACTION_PREV))
            mgr.updateAppWidget(id, v)
        }
    }
}