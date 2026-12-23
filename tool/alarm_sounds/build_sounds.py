"""Builds the Fajr alarm's sounds into android/app/src/main/res/raw/.

    pip install numpy imageio-ffmpeg
    python tool/alarm_sounds/build_sounds.py <adhan.mp3>

The ringtones are synthesised here, so they are the app's own. Each one loops
without a seam: notes that ring past the end carry on at the start.

The adhan was downloaded from assabile.com.
"""

import subprocess
import sys
from pathlib import Path

import imageio_ffmpeg
import numpy as np

RATE = 44100
LOUDER = 1.7
OUT = Path(__file__).parents[2] / "android/app/src/main/res/raw"
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()


def hz(midi):
    return 440 * 2 ** ((midi - 69) / 12)


class Loop:
    def __init__(self, seconds):
        self.samples = np.zeros(int(seconds * RATE))

    def add(self, at, sound, gain=1.0):
        """Mixes in [sound] at [at] seconds, wrapping round the end."""
        where = (int(at * RATE) + np.arange(len(sound))) % len(self.samples)
        np.add.at(self.samples, where, sound * gain)

    def echo(self, delay, gain, times):
        dry = self.samples.copy()
        for i in range(1, times + 1):
            self.samples += np.roll(dry, int(delay * i * RATE)) * gain**i

    def write(self, name, bitrate="96k"):
        # Pushed into a soft limit: louder, without clipping, and the same at
        # both ends of the loop.
        loud = np.tanh(LOUDER * self.samples / np.abs(self.samples).max())
        pcm = (loud / np.abs(loud).max() * 0.92 * 32767).astype("<i2").tobytes()
        encode(
            ["-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "-"],
            name,
            bitrate,
            stdin=pcm,
        )


def encode(source, name, bitrate, filters=None, stdin=None):
    OUT.mkdir(parents=True, exist_ok=True)
    command = [FFMPEG, "-y", "-loglevel", "error", *source]
    if filters:
        command += ["-af", filters]
    # Sound only: a recording's cover picture would become a video track,
    # and Android's player then refuses the file.
    command += ["-vn", "-ac", "1", "-ar", str(RATE), "-c:a", "libvorbis"]
    command += ["-b:a", bitrate, "-map_metadata", "-1", str(OUT / f"{name}.ogg")]
    subprocess.run(command, input=stdin, check=True)


def strike(freq, seconds, partials, attack=0.004):
    """A struck note: (ratio, level, decay seconds) for each partial."""
    t = np.arange(int(seconds * RATE)) / RATE
    note = sum(
        level * np.exp(-t / decay) * np.sin(2 * np.pi * freq * ratio * t)
        for ratio, level, decay in partials
        if freq * ratio < RATE / 2
    )
    fade = np.minimum(1, (seconds - t) / 0.05)
    return note * np.minimum(1, t / attack) * fade


CHIME = [(1, 1, 1.6), (2.76, 0.45, 0.9), (5.4, 0.2, 0.4), (8.9, 0.08, 0.2)]
MARIMBA = [(1, 1, 0.35), (3.93, 0.3, 0.12), (9.2, 0.1, 0.05)]
HARP = [(1, 1, 1.2), (2, 0.5, 0.8), (3, 0.25, 0.5), (4, 0.12, 0.3)]
BELL = [(1, 1, 0.25), (2.0, 0.7, 0.2), (3.01, 0.6, 0.15), (4.2, 0.5, 0.12)]


def chimes():
    loop = Loop(16)
    tune = [72, 76, 79, 84, 81, 79, 76, 79, 74, 77, 81, 86, 84, 81, 79, 76]
    for i, note in enumerate(tune):
        loop.add(i, strike(hz(note), 5, CHIME), 0.8)
        if i % 2 == 0:
            loop.add(i + 0.5, strike(hz(note + 12), 4, CHIME), 0.3)
    loop.echo(0.33, 0.35, 3)
    loop.write("alarm_chimes")


def marimba():
    loop = Loop(9.6)
    step = 0.15
    bars = [
        [72, None, 76, 79, None, 76, 84, None, 79, 76, None, 79, 72, None, 76, None],
        [69, None, 72, 76, None, 72, 81, None, 76, 72, None, 76, 69, None, 72, None],
        [65, None, 69, 72, None, 69, 77, None, 72, 69, None, 72, 65, None, 69, None],
        [67, None, 71, 74, None, 71, 79, None, 74, 79, None, 83, 86, None, 83, None],
    ]
    for b, bar in enumerate(bars):
        for i, note in enumerate(bar):
            at = (b * 16 + i) * step
            if note:
                loop.add(at, strike(hz(note), 1.5, MARIMBA), 0.9)
            if i % 8 == 0:
                loop.add(at, strike(hz(bar[0] - 24), 2, MARIMBA), 0.8)
    loop.echo(0.3, 0.2, 2)
    loop.write("alarm_marimba")


def sunrise():
    loop = Loop(16)
    chords = [[60, 64, 67, 71], [57, 60, 64, 67], [65, 69, 72, 76], [67, 71, 74, 79]]
    for c, chord in enumerate(chords):
        t = np.arange(6 * RATE) / RATE
        swell = np.sin(np.pi * t / 6) ** 2
        for note in chord:
            for detune in (-0.4, 0.4):
                pad = np.sin(2 * np.pi * (hz(note) + detune) * t)
                loop.add(c * 4 - 1, pad * swell, 0.12)
        for i, note in enumerate([*chord, chord[2] + 12, chord[1] + 12, chord[3], chord[2]]):
            loop.add(c * 4 + i * 0.5, strike(hz(note + 12), 3, HARP), 0.6)
    loop.echo(0.375, 0.4, 3)
    loop.write("alarm_sunrise")


def bell():
    """A wind-up clock's bell: a hammer 14 times a second, with rests."""
    loop = Loop(6)
    for burst in range(3):
        for i in range(20):
            tone = 2093 if i % 2 else 2349
            loop.add(burst * 2 + i / 14, strike(tone, 0.6, BELL, 0.001))
    loop.write("alarm_bell")


def beep():
    """A digital clock: four quick beeps a second, a rest, again."""
    loop = Loop(4)
    t = np.arange(int(0.09 * RATE)) / RATE
    tone = np.tanh(2.5 * np.sin(2 * np.pi * 1760 * t))
    tone *= np.minimum(1, np.minimum(t, t[-1] - t) / 0.004)
    for second in range(4):
        for i in range(4):
            loop.add(second + i * 0.125, tone)
    loop.write("alarm_beep")


def adhan(source):
    # The silences at both ends cut, an even level, and a short breath
    # before it starts again.
    trim = "silenceremove=start_periods=1:start_threshold=-45dB"
    encode(
        ["-i", source],
        "alarm_adhan",
        "64k",
        f"highpass=f=80,{trim},areverse,{trim},areverse,"
        "loudnorm=I=-11:TP=-4:LRA=7,afade=t=in:d=0.3,apad=pad_dur=2",
    )


if __name__ == "__main__":
    for build in (chimes, marimba, sunrise, bell, beep):
        build()
    if len(sys.argv) > 1:
        adhan(sys.argv[1])
