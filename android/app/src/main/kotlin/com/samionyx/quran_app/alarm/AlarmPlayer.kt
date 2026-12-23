package com.samionyx.quran_app.alarm

import android.content.ContentResolver
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import com.samionyx.quran_app.R
import java.io.IOException

/**
 * Plays an alarm sound over and over, at the phone's alarm volume. Used for
 * the alarm itself and to try a sound out.
 */
class AlarmPlayer(private val context: Context) {
  private val audio = context.getSystemService(AudioManager::class.java)
  private val handler = Handler(Looper.getMainLooper())
  private var player: MediaPlayer? = null
  private val focus = AudioManager.OnAudioFocusChangeListener {}

  /** [sound] by the app's name for it. [rising] starts softly. */
  fun play(sound: String, rising: Boolean) {
    stop()
    @Suppress("DEPRECATION") // Its successor needs Android 8; the app runs on 7.
    audio.requestAudioFocus(
        focus, AudioManager.STREAM_ALARM, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
    // A sound that cannot be played must not mean no alarm.
    if (!start(uriOf(sound), rising)) start(bundled(R.raw.alarm_chimes), rising)
  }

  fun stop() {
    handler.removeCallbacksAndMessages(null)
    player?.release()
    player = null
    @Suppress("DEPRECATION")
    audio.abandonAudioFocus(focus)
  }

  private fun start(uri: Uri?, rising: Boolean): Boolean {
    if (uri == null) return false
    val next = MediaPlayer()
    try {
      next.setAudioAttributes(
          AudioAttributes.Builder()
              .setUsage(AudioAttributes.USAGE_ALARM)
              .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
              .build())
      next.setWakeMode(context, PowerManager.PARTIAL_WAKE_LOCK)
      next.setDataSource(context, uri)
      next.isLooping = true
      next.prepare()
      next.start()
    } catch (e: IOException) {
      next.release()
      return false
    } catch (e: RuntimeException) {
      // Not a sound, or not one the app may read.
      next.release()
      return false
    }
    player = next
    if (rising) rise(next, 0)
    return true
  }

  /** From two fifths of the volume to all of it in twenty seconds. */
  private fun rise(of: MediaPlayer, step: Int) {
    if (player !== of) return
    val volume = 0.4f + 0.6f * step / RISE_STEPS
    of.setVolume(volume, volume)
    if (step < RISE_STEPS) handler.postDelayed({ rise(of, step + 1) }, 1000)
  }

  private fun uriOf(sound: String): Uri? = when (sound) {
    "adhan" -> bundled(R.raw.alarm_adhan)
    "sunrise" -> bundled(R.raw.alarm_sunrise)
    "marimba" -> bundled(R.raw.alarm_marimba)
    "bell" -> bundled(R.raw.alarm_bell)
    "beep" -> bundled(R.raw.alarm_beep)
    "phone" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
    else -> bundled(R.raw.alarm_chimes)
  }

  private fun bundled(resource: Int): Uri = Uri.Builder()
      .scheme(ContentResolver.SCHEME_ANDROID_RESOURCE)
      .authority(context.packageName)
      .appendPath(resource.toString())
      .build()

  private companion object {
    const val RISE_STEPS = 20
  }
}
