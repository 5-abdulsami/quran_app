package com.samionyx.quran_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.speech.RecognizerIntent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

// Voice search. The phone's own speech window listens and hands back text, so
// the app never hears the microphone and needs no permission for it.
class VoiceInput(private val activity: Activity, messenger: BinaryMessenger) {
    private var pending: MethodChannel.Result? = null

    init {
        MethodChannel(messenger, "quran_app/voice").setMethodCallHandler { call, result ->
            if (call.method == "listen") {
                listen(call.argument("language"), call.argument("prompt"), result)
            } else {
                result.notImplemented()
            }
        }
    }

    // Answers with everything the phone thinks was said, likeliest first;
    // empty when the reader closed the window.
    private fun listen(language: String?, prompt: String?, result: MethodChannel.Result) {
        if (pending != null) {
            result.success(emptyList<String>())
            return
        }
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_WEB_SEARCH,
            )
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, language)
            .putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5)
        try {
            pending = result
            activity.startActivityForResult(intent, REQUEST)
        } catch (e: ActivityNotFoundException) {
            pending = null
            result.error("unavailable", "No speech recognition on this phone", null)
        }
    }

    /** True when the result was this class's to handle. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val heard = data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
        pending?.success(
            if (resultCode == Activity.RESULT_OK && heard != null) heard else emptyList<String>(),
        )
        pending = null
        return true
    }

    private companion object {
        const val REQUEST = 7301
    }
}
