package com.melika.nekaseda

import android.content.Context
import android.content.Intent
import android.view.KeyEvent

object MediaControl {
    fun send(context: Context, action: String) {
        val keyCode = when (action) {
            NekaWidget.ACTION_PLAY -> KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE
            NekaWidget.ACTION_NEXT -> KeyEvent.KEYCODE_MEDIA_NEXT
            NekaWidget.ACTION_PREV -> KeyEvent.KEYCODE_MEDIA_PREVIOUS
            else -> return
        }
        // Down event
        val down = Intent(Intent.ACTION_MEDIA_BUTTON).apply {
            setPackage(context.packageName)
            putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
        }
        context.sendBroadcast(down)
        // Up event
        val up = Intent(Intent.ACTION_MEDIA_BUTTON).apply {
            setPackage(context.packageName)
            putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_UP, keyCode))
        }
        context.sendBroadcast(up)
    }
}