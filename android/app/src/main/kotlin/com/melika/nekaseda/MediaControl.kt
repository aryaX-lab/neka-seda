package com.melika.nekaseda

import android.content.ComponentName
import android.content.Context
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat

object MediaControl {
    fun send(context: Context, action: String) {
        val browser = MediaBrowserCompat(context,
            ComponentName(context, "com.ryanheise.audioservice.AudioService"),
            object : MediaBrowserCompat.ConnectionCallback() {
                override fun onConnected() {
                    try {
                        val controller = MediaControllerCompat(context, browser.sessionToken)
                        when (action) {
                            NekaWidget.ACTION_PLAY -> if (controller.playbackState?.state == android.support.v4.media.session.PlaybackStateCompat.STATE_PLAYING) controller.transportControls.pause() else controller.transportControls.play()
                            NekaWidget.ACTION_NEXT -> controller.transportControls.skipToNext()
                            NekaWidget.ACTION_PREV -> controller.transportControls.skipToPrevious()
                        }
                    } catch (_: Exception) {}
                    browser.disconnect()
                }
            }, null)
        browser.connect()
    }
}