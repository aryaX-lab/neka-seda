import es.antonborri.home_widget.HomeWidgetPlugin
package com.melika.nekaseda

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "neka/bridge").setMethodCallHandler { call, result ->
            if (call.method == "setState") {
                val prefs = getSharedPreferences("neka_bridge", MODE_PRIVATE)
                prefs.edit()
                    .putString("title", call.argument<String>("title") ?: "")
                    .putString("artist", call.argument<String>("artist") ?: "")
                    .putBoolean("playing", call.argument<Boolean>("playing") ?: false)
                    .putString("cover", call.argument<String>("cover") ?: "")
                    .apply()
                NekaWidget.updateAll(this)
                NekaTile.request(this)
                result.success(null)
            } else result.notImplemented()
        }
    }
}