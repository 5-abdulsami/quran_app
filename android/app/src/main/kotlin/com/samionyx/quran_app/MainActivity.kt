package com.samionyx.quran_app

import android.content.Intent
import android.hardware.GeomagneticField
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import com.ryanheise.audioservice.AudioServiceActivity
import com.samionyx.quran_app.alarm.AlarmBridge
import com.samionyx.quran_app.alarm.AlarmService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity (a FlutterActivity) connects background recitation
// playback to the app.
class MainActivity : AudioServiceActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        showOverLockScreen()
        super.onCreate(savedInstanceState)
        AlarmBridge.onRingingChanged = ::showOverLockScreen
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        showOverLockScreen()
    }

    override fun onStop() {
        super.onStop()
        AlarmBridge.stopPreview()
    }

    override fun onDestroy() {
        AlarmBridge.onRingingChanged = null
        super.onDestroy()
    }

    // While the Fajr alarm rings, and only then, the app wakes the screen
    // and shows over the lock screen; afterwards the phone is locked again.
    private fun showOverLockScreen() {
        val ringing = AlarmService.ringing != null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(ringing)
            setTurnScreenOn(ringing)
        }
        var flags = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1) {
            @Suppress("DEPRECATION") // For Android 7 and 8.0.
            flags = flags or
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
        }
        if (ringing) window.addFlags(flags) else if (wasRinging) window.clearFlags(flags)
        wasRinging = ringing
    }

    private var wasRinging = false

    private var voiceInput: VoiceInput? = null

    @Deprecated("Deprecated in Java") // What a FlutterActivity still gets.
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (voiceInput?.onActivityResult(requestCode, resultCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AlarmBridge.attach(flutterEngine.dartExecutor.binaryMessenger, this)
        voiceInput = VoiceInput(this, flutterEngine.dartExecutor.binaryMessenger)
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
