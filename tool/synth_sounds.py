#!/usr/bin/env python3
"""Synthesizes every sound effect in the game. Standard library only.

Usage: python3 tool/synth_sounds.py
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"


def silence(seconds):
    return [0.0] * int(RATE * seconds)


def mix(track, sound, at):
    start = int(RATE * at)
    if len(track) < start + len(sound):
        track.extend([0.0] * (start + len(sound) - len(track)))
    for i, value in enumerate(sound):
        track[start + i] += value


def bubble(freq, seconds, rise, gain):
    """One "glug": a sine that sweeps up in pitch while it dies away."""
    out = []
    phase = 0.0
    n = int(RATE * seconds)
    for i in range(n):
        t = i / n
        phase += 2 * math.pi * freq * (1 + rise * t * t) / RATE
        attack = min(1.0, i / (RATE * 0.006))
        envelope = attack * math.exp(-4.2 * t) * (1 - t)
        tone = math.sin(phase) + 0.28 * math.sin(2 * phase)
        out.append(gain * envelope * tone)
    return out


def trickle(seconds, gain, rng):
    """Soft band-limited noise: the liquid running underneath the glugs."""
    out = []
    low = slow = 0.0
    n = int(RATE * seconds)
    for i in range(n):
        low += 0.22 * (rng.uniform(-1, 1) - low)
        slow += 0.04 * (low - slow)
        t = i / n
        envelope = min(1.0, t / 0.12) * min(1.0, (1 - t) / 0.25)
        out.append(gain * envelope * (low - slow))
    return out


def bell(freq, seconds, gain):
    out = []
    n = int(RATE * seconds)
    for i in range(n):
        s = i / RATE
        attack = min(1.0, s / 0.004)
        value = (
            math.sin(2 * math.pi * freq * s) * math.exp(-5 * s)
            + 0.45 * math.sin(2 * math.pi * freq * 2 * s) * math.exp(-8 * s)
            + 0.18 * math.sin(2 * math.pi * freq * 3.01 * s) * math.exp(-12 * s)
        )
        fade = min(1.0, (n - i) / (RATE * 0.03))
        out.append(gain * attack * fade * value)
    return out


def pour(units):
    """Pitch climbs glug by glug, like a bottle filling up."""
    rng = random.Random(units)
    track = silence(0.05)
    glugs = units + 1
    step = 0.105
    for i in range(glugs):
        freq = 250 + 60 * i + rng.uniform(-14, 14)
        mix(track, bubble(freq, 0.17, 0.85, 0.55), i * step)
        mix(track, bubble(freq * 1.9, 0.07, 0.6, 0.12), i * step + 0.03)
    mix(track, trickle(glugs * step + 0.12, 0.35, rng), 0)
    return track


def tube_complete():
    track = []
    mix(track, bubble(330, 0.12, 1.2, 0.35), 0)
    for i, freq in enumerate((783.99, 1046.5, 1318.5)):
        mix(track, bell(freq, 0.6, 0.3), 0.05 + i * 0.07)
    return track


def win():
    track = []
    melody = (523.25, 659.25, 783.99, 1046.5)
    for i, freq in enumerate(melody):
        mix(track, bell(freq, 0.8, 0.26), i * 0.11)
    for freq in (523.25, 783.99, 1046.5, 1318.5):
        mix(track, bell(freq, 1.3, 0.17), 0.48)
    return track


def tap():
    return bubble(520, 0.07, 0.5, 0.5)


def invalid():
    track = []
    mix(track, bubble(190, 0.09, -0.25, 0.6), 0)
    mix(track, bubble(160, 0.11, -0.25, 0.6), 0.09)
    return track


def coin():
    track = []
    mix(track, bell(1318.5, 0.25, 0.28), 0)
    mix(track, bell(1760.0, 0.45, 0.28), 0.06)
    return track


def save(name, samples):
    peak = max(abs(v) for v in samples)
    scale = 0.85 / peak
    data = b"".join(struct.pack("<h", int(v * scale * 32767)) for v in samples)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data)
    print(f"{name}: {len(samples) / RATE:.2f} s")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for units in range(1, 5):
        save(f"pour{units}", pour(units))
    save("complete", tube_complete())
    save("win", win())
    save("tap", tap())
    save("invalid", invalid())
    save("coin", coin())


if __name__ == "__main__":
    main()
