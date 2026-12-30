#!/usr/bin/env python3
"""
Original procedural audio synthesizer for Sweets Tray (صينية الحلا).
Generates 100% original royalty-free WAV audio assets using pure Python DSP
(Karplus-Strong plucked oud strings, modal ceramic taps, liquid coffee pour, chimes).
"""

import math
import os
import random
import struct
import wave

SAMPLE_RATE = 22050
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")


def save_wav(filename: str, samples: list[float], sample_rate: int = SAMPLE_RATE) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, filename)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.88 / peak if peak > 0.88 else 1.0
    raw = bytearray()
    for s in samples:
        v = max(-1.0, min(1.0, s * scale))
        raw += struct.pack("<h", int(v * 32767.0))
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        wf.writeframes(raw)


def karplus_strong(freq: float, duration: float, decay: float = 0.996, brightness: float = 0.55, seed: int = 1) -> list[float]:
    """Warm plucked string synthesis tuned for wooden-body Arabic oud."""
    rng = random.Random(seed)
    n_samples = int(duration * SAMPLE_RATE)
    period = max(2, int(round(SAMPLE_RATE / freq)))
    # Smooth initial pluck burst (warm thumb/risha pluck rather than harsh white noise)
    buf = []
    prev = 0.0
    for i in range(period):
        raw = rng.uniform(-1.0, 1.0)
        # Low-pass pluck excitation
        val = prev * (1.0 - brightness) + raw * brightness
        prev = val
        buf.append(val)
    # Remove DC offset
    mean = sum(buf) / len(buf)
    buf = [x - mean for x in buf]

    out = [0.0] * n_samples
    idx = 0
    lp = 0.0
    for i in range(n_samples):
        curr = buf[idx]
        nxt = buf[(idx + 1) % period]
        # Averaging filter + subtle wooden body low-pass
        filtered = decay * 0.5 * (curr + nxt)
        buf[idx] = filtered
        # Warm body resonance smoothing
        lp = lp * 0.35 + curr * 0.65
        # Soft attack (3 ms) & smooth tail fade
        env = 1.0
        if i < 70:
            env = i / 70.0
        elif i > n_samples - 800:
            env = max(0.0, (n_samples - i) / 800.0)
        out[i] = lp * env
        idx = (idx + 1) % period
    return out


def add_reverb(samples: list[float], wet: float = 0.22) -> list[float]:
    """Gentle warm majlis room reverb using multi-tap feedback comb delays."""
    n = len(samples)
    out = samples[:]
    delays = [int(0.037 * SAMPLE_RATE), int(0.061 * SAMPLE_RATE), int(0.089 * SAMPLE_RATE), int(0.127 * SAMPLE_RATE)]
    gains = [0.36, 0.28, 0.21, 0.14]
    for d, g in zip(delays, gains):
        for i in range(d, n):
            out[i] += out[i - d] * g * wet
    return out


def generate_oud_loop() -> None:
    """Calm 16-second seamless Arabic Maqam Hijaz / Bayati oud loop."""
    bpm = 75.0
    beat = 60.0 / bpm  # 0.8s per beat
    total_beats = 20   # 16.0 seconds
    total_samples = int(total_beats * beat * SAMPLE_RATE)
    mix = [0.0] * total_samples

    # Frequencies in D Maqam Hijaz: D, Eb, F#, G, A, Bb, C, D
    notes = {
        "D2": 73.42, "A2": 110.00, "D3": 146.83, "Eb3": 155.56,
        "F#3": 185.00, "G3": 196.00, "A3": 220.00, "Bb3": 233.08,
        "C4": 261.63, "D4": 293.66, "Eb4": 311.13,
    }

    # (start_beat, note_name, duration_beats, amp, brightness)
    melody = [
        # Bar 1: Gentle warm drone + ascending Hijaz motif
        (0.0, "D2", 4.0, 0.34, 0.30),
        (0.0, "D3", 2.0, 0.42, 0.48),
        (1.0, "F#3", 1.5, 0.38, 0.50),
        (2.0, "G3", 1.5, 0.40, 0.52),
        (3.0, "A3", 2.2, 0.45, 0.50),
        # Bar 2: Expressive ornaments
        (4.0, "A2", 4.0, 0.28, 0.30),
        (4.5, "Bb3", 1.2, 0.38, 0.52),
        (5.5, "A3", 1.2, 0.36, 0.48),
        (6.5, "G3", 1.2, 0.36, 0.48),
        (7.25, "F#3", 1.5, 0.40, 0.46),
        # Bar 3: High phrase (warm hospitality feel)
        (8.0, "D2", 4.0, 0.34, 0.30),
        (8.0, "D3", 1.5, 0.38, 0.46),
        (9.0, "A3", 1.5, 0.42, 0.52),
        (10.0, "D4", 2.0, 0.40, 0.50),
        (11.0, "C4", 1.2, 0.35, 0.48),
        (11.5, "Bb3", 1.5, 0.38, 0.48),
        # Bar 4: Gentle resolution
        (12.0, "A2", 4.0, 0.28, 0.30),
        (12.5, "A3", 1.8, 0.40, 0.48),
        (14.0, "G3", 1.2, 0.36, 0.46),
        (14.75, "F#3", 1.5, 0.38, 0.46),
        (15.5, "Eb3", 1.4, 0.36, 0.45),
        # Bar 5: Calm breath back to home D
        (16.0, "D2", 4.0, 0.34, 0.30),
        (16.25, "D3", 2.5, 0.42, 0.46),
        (17.5, "A3", 1.5, 0.32, 0.42),
        (18.5, "F#3", 1.2, 0.30, 0.42),
        (19.25, "Eb3", 0.9, 0.28, 0.40),
    ]

    for idx, (st_b, note, dur_b, amp, bright) in enumerate(melody):
        s_start = int(st_b * beat * SAMPLE_RATE)
        tone = karplus_strong(notes[note], dur_b * beat, decay=0.9955, brightness=bright, seed=100 + idx)
        for i, v in enumerate(tone):
            pos = (s_start + i) % total_samples  # Wrap tail for seamless looping!
            mix[pos] += v * amp

    mix = add_reverb(mix, wet=0.26)
    # Crossfade very edges slightly to eliminate any loop click
    fade = 220
    for i in range(fade):
        t = i / float(fade)
        mix[i] = mix[i] * t + mix[total_samples - fade + i] * (1.0 - t)
    save_wav("oud_loop.wav", mix)


def generate_ceramic_taps() -> None:
    """Warm porcelain/ceramic placement taps with subtle pitch variants."""
    variants = [
        (780.0, 1460.0, 290.0),
        (845.0, 1580.0, 315.0),
        (730.0, 1380.0, 270.0),
    ]
    for idx, (f1, f2, f_body) in enumerate(variants):
        dur = 0.14
        n = int(dur * SAMPLE_RATE)
        rng = random.Random(30 + idx)
        out = []
        for i in range(n):
            t = i / SAMPLE_RATE
            click = rng.uniform(-1.0, 1.0) * math.exp(-t * 280.0) * 0.28
            ceramic = math.sin(2 * math.pi * f1 * t) * math.exp(-t * 42.0) * 0.45
            overtone = math.sin(2 * math.pi * f2 * t) * math.exp(-t * 68.0) * 0.24
            wood_thud = math.sin(2 * math.pi * f_body * t) * math.exp(-t * 32.0) * 0.45
            out.append(click + ceramic + overtone + wood_thud)
        save_wav(f"ceramic_place_{idx}.wav", out)


def generate_pickup_and_ui() -> None:
    # Soft pickup lift
    dur = 0.09
    n = int(dur * SAMPLE_RATE)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        f = 420.0 + 340.0 * (t / dur)
        v = math.sin(2 * math.pi * f * t) * math.exp(-t * 38.0) * 0.55
        out.append(v)
    save_wav("pickup_soft.wav", out)

    # UI tap (warm wood click)
    n2 = int(0.075 * SAMPLE_RATE)
    out2 = []
    for i in range(n2):
        t = i / SAMPLE_RATE
        v = (math.sin(2 * math.pi * 520.0 * t) * 0.5 + math.sin(2 * math.pi * 980.0 * t) * 0.25) * math.exp(-t * 58.0)
        out2.append(v)
    save_wav("ui_tap.wav", out2)

    # Invalid drop (double muted wooden knock)
    n3 = int(0.22 * SAMPLE_RATE)
    out3 = [0.0] * n3
    for offset in (0.0, 0.075):
        s0 = int(offset * SAMPLE_RATE)
        for i in range(int(0.09 * SAMPLE_RATE)):
            t = i / SAMPLE_RATE
            if s0 + i < n3:
                out3[s0 + i] += math.sin(2 * math.pi * (195.0 - 40.0 * t) * t) * math.exp(-t * 36.0) * 0.65
    save_wav("invalid_wood.wav", out3)


def generate_clear_chime() -> None:
    """Warm qanun/oud harmonic chime (pitch-shifted up by AudioManager for combos)."""
    dur = 0.65
    n = int(dur * SAMPLE_RATE)
    s1 = karplus_strong(440.0, dur, decay=0.9965, brightness=0.62, seed=501)
    s2 = karplus_strong(659.25, dur * 0.9, decay=0.996, brightness=0.68, seed=502)
    out = [0.0] * n
    delay = int(0.045 * SAMPLE_RATE)
    for i in range(n):
        out[i] += s1[i] * 0.65
        if i >= delay and (i - delay) < len(s2):
            out[i] += s2[i - delay] * 0.55
        # Soft brass bell shimmer
        t = i / SAMPLE_RATE
        out[i] += math.sin(2 * math.pi * 1318.5 * t) * math.exp(-t * 8.5) * 0.14
    save_wav("clear_chime.wav", add_reverb(out, 0.25))


def generate_coffee_pour() -> None:
    """Warm Arabic coffee pouring into finjan + steam + gentle cup clink."""
    dur = 1.05
    n = int(dur * SAMPLE_RATE)
    rng = random.Random(808)
    out = [0.0] * n
    y1 = 0.0
    y2 = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        # Pour envelope
        env = math.sin(min(1.0, t / 0.15) * math.pi * 0.5) * math.exp(-max(0.0, t - 0.62) * 5.0)
        noise = rng.uniform(-1.0, 1.0)
        # Rising pitch resonant filter simulating cup filling up
        center_f = 580.0 + 720.0 * min(1.0, t / 0.85)
        w = 2.0 * math.pi * center_f / SAMPLE_RATE
        r = 0.92
        y0 = noise * 0.18 + 2.0 * r * math.cos(w) * y1 - (r * r) * y2
        y2 = y1
        y1 = y0
        # Subtle bubbling modulation
        bubble = 0.75 + 0.25 * math.sin(2.0 * math.pi * 19.0 * t + 1.5 * math.sin(2.0 * math.pi * 7.0 * t))
        # Gentle steam hiss
        steam = noise * 0.08 * math.exp(-abs(t - 0.48) * 3.0)
        out[i] = (y0 * bubble + steam) * env * 0.8
        # Delicate porcelain cup clink at t=0.82
        if t >= 0.80:
            tc = t - 0.80
            out[i] += (math.sin(2 * math.pi * 1820.0 * tc) * 0.24 + math.sin(2 * math.pi * 2740.0 * tc) * 0.12) * math.exp(-tc * 24.0)
    save_wav("coffee_pour.wav", out)


def generate_special_fanfares() -> None:
    # Golden Date sparkle cascade
    dur = 0.95
    n = int(dur * SAMPLE_RATE)
    out = [0.0] * n
    freqs = [587.33, 739.99, 880.0, 1174.66, 1479.98]
    for idx, f in enumerate(freqs):
        s0 = int(idx * 0.065 * SAMPLE_RATE)
        tone = karplus_strong(f, 0.6, decay=0.997, brightness=0.72, seed=700 + idx)
        for i, v in enumerate(tone):
            if s0 + i < n:
                out[s0 + i] += v * 0.45
                t = i / SAMPLE_RATE
                out[s0 + i] += math.sin(2 * math.pi * f * 2.0 * t) * math.exp(-t * 9.0) * 0.12
    save_wav("golden_sparkle.wav", add_reverb(out, 0.3))

    # Guest happy hospitality flourish
    dur_g = 0.78
    ng = int(dur_g * SAMPLE_RATE)
    out_g = [0.0] * ng
    for idx, f in enumerate([392.0, 493.88, 587.33, 783.99]):
        s0 = int(idx * 0.08 * SAMPLE_RATE)
        tone = karplus_strong(f, 0.5, decay=0.9965, brightness=0.62, seed=750 + idx)
        for i, v in enumerate(tone):
            if s0 + i < ng:
                out_g[s0 + i] += v * 0.5
    save_wav("guest_happy.wav", add_reverb(out_g, 0.25))

    # Perfect clear celebration fanfare
    dur_p = 1.45
    np_len = int(dur_p * SAMPLE_RATE)
    out_p = [0.0] * np_len
    for idx, f in enumerate([293.66, 369.99, 440.0, 587.33, 739.99, 880.0, 1174.66]):
        s0 = int(idx * 0.075 * SAMPLE_RATE)
        tone = karplus_strong(f, 0.85, decay=0.9975, brightness=0.68, seed=850 + idx)
        for i, v in enumerate(tone):
            if s0 + i < np_len:
                out_p[s0 + i] += v * 0.42
    save_wav("perfect_clear.wav", add_reverb(out_p, 0.32))

    # Brass tray lid lift whoosh + warm chime
    dur_l = 0.85
    nl = int(dur_l * SAMPLE_RATE)
    rng = random.Random(909)
    out_l = [0.0] * nl
    lp = 0.0
    for i in range(nl):
        t = i / SAMPLE_RATE
        lp = lp * 0.86 + rng.uniform(-1.0, 1.0) * 0.14
        whoosh = lp * math.sin(min(1.0, t / dur_l) * math.pi) * 0.35
        chime = (math.sin(2 * math.pi * 587.33 * t) * 0.32 + math.sin(2 * math.pi * 880.0 * t) * 0.22) * math.exp(-t * 4.5)
        out_l[i] = whoosh + chime
    save_wav("lid_lift.wav", out_l)

    # Graceful game over oud cadence
    dur_go = 1.25
    ngo = int(dur_go * SAMPLE_RATE)
    out_go = [0.0] * ngo
    for idx, f in enumerate([392.0, 369.99, 311.13, 293.66]):
        s0 = int(idx * 0.20 * SAMPLE_RATE)
        tone = karplus_strong(f, 0.65, decay=0.995, brightness=0.42, seed=950 + idx)
        for i, v in enumerate(tone):
            if s0 + i < ngo:
                out_go[s0 + i] += v * 0.5
    save_wav("game_over.wav", add_reverb(out_go, 0.28))


if __name__ == "__main__":
    print("Generating original Sweets Tray audio assets...")
    generate_oud_loop()
    generate_ceramic_taps()
    generate_pickup_and_ui()
    generate_clear_chime()
    generate_coffee_pour()
    generate_special_fanfares()
    print(f"Done! Wrote audio files to {OUT_DIR}")
