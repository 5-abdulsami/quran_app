package com.samionyx.quran_app

import android.hardware.GeomagneticField
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity (a FlutterActivity) connects background recitation
// playback to the app.
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The Qibla compass: Android's compass points to magnetic north, so
        // the app asks the system's own magnetic model how far that is from
        // true north here.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "quran_app/geomagnetic")
            .setMethodCallHandler { call, result ->
                if (call.method == "declination") {
                    val lat = call.argument<Double>("latitude")
                    val lng = call.argument<Double>("longitude")
                    if (lat == null || lng == null) {
                        result.error("args", "latitude and longitude are required", null)
                    } else {
                        val field = GeomagneticField(
                            lat.toFloat(), lng.toFloat(), 0f, System.currentTimeMillis(),
                        )
                        result.success(field.declination.toDouble())
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
