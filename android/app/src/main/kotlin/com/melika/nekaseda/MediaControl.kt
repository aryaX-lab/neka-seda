package com.melika.nekaseda

import android.content.ComponentName
import android.content.Context
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.MediaControllerCompat
import android.support.v4.media.session.PlaybackStateCompat

object MediaControl {
    fun send(context: Context, action: String) {
        lateinit var browser: MediaBrowserCompat
        browser = MediaBrowserCompat(
            context,
            ComponentName(context, "com.ryanheise.audioservice.AudioService"),
            object : MediaBrowserCompat.ConnectionCallback() {
                override fun onConnected() {
                    val controller = try {
                        MediaControllerCompat(context, browser.sessionToken)
                    } catch (e: Exception) {
                        browser.disconnect()
                        return
                    }
                    try {
                        when (action) {
                            NekaWidget.ACTION_PLAY -> {
                                val state = controller.playbackState?.state
                                if (state == PlaybackStateCompat.STATE_PLAYING) {
                                    controller.transportControls.pause()
                                } else {
                                    controller.transportControls.play()
                                }
                            }
                            NekaWidget.ACTION_NEXT -> controller.transportControls.skipToNext()
                            NekaWidget.ACTION_PREV -> controller.transportControls.skipToPrevious()
                        }
                    } catch (_: Exception) {
                    }
                    browser.disconnect()
                }
            },
            null
        )
        browser.connect()
    }
}