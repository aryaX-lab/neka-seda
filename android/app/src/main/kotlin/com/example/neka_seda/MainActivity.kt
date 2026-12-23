package com.example.neka_seda

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.audiofx.Equalizer
import android.media.audiofx.Visualizer
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private var equalizer: Equalizer? = null
    private var visualizer: Visualizer? = null
    private var sink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/eq").setMethodCallHandler { call, result ->
            val method = call.method
            if (method == "init") {
                val sid = call.argument<Int>("sessionId") ?: 0
                try {
                    equalizer?.release()
                    equalizer = Equalizer(0, sid)
                    equalizer?.enabled = true
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            } else if (method == "setBands") {
                val bands = call.argument<List<Double>>("bands") ?: emptyList()
                try {
                    val eq = equalizer
                    if (eq != null) {
                        val n = eq.numberOfBands.toInt()
                        for (i in 0 until minOf(n, bands.size)) {
                            eq.setBandLevel(i.toShort(), (bands[i] * 100).toInt().toShort())
                        }
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            } else if (method == "setEnabled") {
                val en = call.argument<Boolean>("enabled") ?: false
                try {
                    equalizer?.enabled = en
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/notify").setMethodCallHandler { call, result ->
            val method = call.method
            if (method == "post") {
                val title = call.argument<String>("title") ?: "نکا صدا"
                val body = call.argument<String>("body") ?: ""
                try {
                    val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
                    val chId = "neka_events"
                    if (Build.VERSION.SDK_INT >= 26) {
                        nm.createNotificationChannel(NotificationChannel(chId, "رویدادها", NotificationManager.IMPORTANCE_DEFAULT))
                    }
                    val b = if (Build.VERSION.SDK_INT >= 26) {
                        android.app.Notification.Builder(this, chId)
                    } else {
                        @Suppress("DEPRECATION")
                        android.app.Notification.Builder(this)
                    }
                    b.setSmallIcon(android.R.drawable.ic_dialog_info)
                        .setContentTitle(title)
                        .setContentText(body)
                        .setAutoCancel(true)
                    nm.notify((System.currentTimeMillis() % 100000).toInt(), b.build())
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/visualizer").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, events: EventChannel.EventSink?) {
                sink = events
                val sid = args as? Int ?: 0
                try {
                    visualizer?.release()
                    visualizer = Visualizer(sid)
                    visualizer?.captureSize = Visualizer.getCaptureSizeRange()[1]
                    visualizer?.setDataCaptureListener(object : Visualizer.OnDataCaptureListener {
                        override fun onWaveFormDataCapture(v: Visualizer?, waveform: ByteArray?, samplingRate: Int) {
                            val l = waveform?.map { it.toInt() }
                            mainHandler.post { sink?.success(l) }
                        }
                        override fun onFftDataCapture(v: Visualizer?, fft: ByteArray?, samplingRate: Int) {
                            val l = fft?.map { it.toInt() }
                            mainHandler.post { sink?.success(l) }
                        }
                    }, Visualizer.getMaxCaptureRate() / 2, true, true)
                    visualizer?.enabled = true
                } catch (e: Exception) {
                    mainHandler.post { sink?.success(null) }
                }
            }
            override fun onCancel(args: Any?) {
                try { visualizer?.release() } catch (e: Exception) {}
                visualizer = null
                sink = null
            }
        })
    }

    override fun onDestroy() {
        try { equalizer?.release(); visualizer?.release() } catch (e: Exception) {}
        super.onDestroy()
    }
}