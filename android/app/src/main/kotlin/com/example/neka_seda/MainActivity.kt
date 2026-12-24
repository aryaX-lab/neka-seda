package com.example.neka_seda

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.media.audiofx.Equalizer
import android.media.audiofx.Visualizer
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private var equalizer: Equalizer? = null
    private var visualizer: Visualizer? = null
    private var sink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var sensorManager: SensorManager? = null
    private var proximitySensor: Sensor? = null
    private var proximityListener: SensorEventListener? = null
    private var speechRecognizer: SpeechRecognizer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/eq").setMethodCallHandler { call, result ->
            val method = call.method
            if (method == "init") {
                val sid = call.argument<Int>("sessionId") ?: 0
                try { equalizer?.release(); equalizer = Equalizer(0, sid); equalizer?.enabled = true; result.success(true) } catch (e: Exception) { result.success(false) }
            } else if (method == "setBands") {
                val bands = call.argument<List<Double>>("bands") ?: emptyList()
                try { val eq = equalizer; if (eq != null) { val n = eq.numberOfBands.toInt(); for (i in 0 until minOf(n, bands.size)) eq.setBandLevel(i.toShort(), (bands[i] * 100).toInt().toShort()) }; result.success(true) } catch (e: Exception) { result.success(false) }
            } else if (method == "setEnabled") {
                val en = call.argument<Boolean>("enabled") ?: false
                try { equalizer?.enabled = en; result.success(true) } catch (e: Exception) { result.success(false) }
            } else { result.notImplemented() }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/notify").setMethodCallHandler { call, result ->
            val method = call.method
            if (method == "post") {
                val title = call.argument<String>("title") ?: "نکا صدا"
                val body = call.argument<String>("body") ?: ""
                try {
                    val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
                    val chId = "neka_events"
                    if (Build.VERSION.SDK_INT >= 26) nm.createNotificationChannel(NotificationChannel(chId, "رویدادها", NotificationManager.IMPORTANCE_DEFAULT))
                    val b = if (Build.VERSION.SDK_INT >= 26) android.app.Notification.Builder(this, chId) else @Suppress("DEPRECATION") android.app.Notification.Builder(this)
                    b.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle(title).setContentText(body).setAutoCancel(true)
                    nm.notify((System.currentTimeMillis() % 100000).toInt(), b.build())
                    result.success(true)
                } catch (e: Exception) { result.success(false) }
            } else { result.notImplemented() }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/proximity").setMethodCallHandler { call, result ->
            if (call.method == "start") {
                sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
                proximitySensor = sensorManager?.getDefaultSensor(Sensor.TYPE_PROXIMITY)
                if (proximitySensor != null) {
                    proximityListener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent) {
                            val distance = event.values[0]
                            mainHandler.post { sink?.success(distance) }
                        }
                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }
                    sensorManager?.registerListener(proximityListener, proximitySensor, SensorManager.SENSOR_DELAY_NORMAL)
                    result.success(true)
                } else { result.success(false) }
            } else { result.notImplemented() }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/voice").setMethodCallHandler { call, result ->
            if (call.method == "startListening") {
                speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this)
                speechRecognizer?.setRecognitionListener(object : RecognitionListener {
                    override fun onResults(results: android.os.Bundle?) {
                        val matches = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        if (matches != null && matches.isNotEmpty()) {
                            mainHandler.post { MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/voice").invokeMethod("command", matches[0]) }
                        }
                    }
                    override fun onError(error: Int) {}
                    override fun onReadyForSpeech(params: android.os.Bundle?) {}
                    override fun onBeginningOfSpeech() {}
                    override fun onRmsChanged(rmsdB: Float) {}
                    override fun onBufferReceived(buffer: ByteArray?) {}
                    override fun onEndOfSpeech() {}
                    override fun onPartialResults(partialResults: android.os.Bundle?) {}
                    override fun onEvent(eventType: Int, params: android.os.Bundle?) {}
                })
                val intent = android.content.Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE, "fa-IR")
                }
                speechRecognizer?.startListening(intent)
                result.success(true)
            } else { result.notImplemented() }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "neka/visualizer").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, events: EventChannel.EventSink?) {
                sink = events; val sid = args as? Int ?: 0
                try {
                    visualizer?.release(); visualizer = Visualizer(sid)
                    visualizer?.captureSize = Visualizer.getCaptureSizeRange()[1]
                    visualizer?.setDataCaptureListener(object : Visualizer.OnDataCaptureListener {
                        override fun onWaveFormDataCapture(v: Visualizer?, waveform: ByteArray?, samplingRate: Int) { val l = waveform?.map { it.toInt() }; mainHandler.post { sink?.success(l) } }
                        override fun onFftDataCapture(v: Visualizer?, fft: ByteArray?, samplingRate: Int) { val l = fft?.map { it.toInt() }; mainHandler.post { sink?.success(l) } }
                    }, Visualizer.getMaxCaptureRate() / 2, true, true)
                    visualizer?.enabled = true
                } catch (e: Exception) { mainHandler.post { sink?.success(null) } }
            }
            override fun onCancel(args: Any?) { try { visualizer?.release() } catch (e: Exception) {}; visualizer = null; sink = null }
        })
    }

    override fun onDestroy() {
        try {
            equalizer?.release()
            visualizer?.release()
            if (proximityListener != null) {
                sensorManager?.unregisterListener(proximityListener)
            }
            speechRecognizer?.destroy()
        } catch (e: Exception) {
            /* cleanup optional */
        }
        super.onDestroy()
    }
}