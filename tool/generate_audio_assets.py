from pathlib import Path
import math
import random
import wave
import struct

OUT = Path("assets/audio")
OUT.mkdir(parents=True, exist_ok=True)
RATE = 44100

def render(name, duration, layers):
    count = int(RATE * duration)
    samples = []
    delay = int(RATE * 0.045)
    for i in range(count):
        t = i / RATE
        value = 0.0
        for layer in layers:
            kind = layer[0]
            if kind == "tone":
                _, freq, amp, decay, sweep = layer
                env = math.exp(-t / decay)
                phase = 2 * math.pi * (freq * t + sweep * t * t / 2)
                value += amp * env * math.sin(phase)
            elif kind == "noise":
                _, amp, decay = layer
                value += amp * math.exp(-t / decay) * (random.random() * 2 - 1)
            elif kind == "echo":
                _, freq, amp, start, decay = layer
                if t >= start:
                    q = t - start
                    value += amp * math.exp(-q / decay) * math.sin(2 * math.pi * freq * q)
        # Gentle saturation acts as a light peak compressor; no harsh transient.
        value = math.tanh(value * 1.35) * 0.72
        samples.append(max(-1.0, min(1.0, value)))
    path = OUT / name
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h", int(s * 32767)) for s in samples))
    print(f"{path}: {duration:.2f}s")

# One fused UI impact: soft digital tick + rounded low body + very short, quiet room-like tail.
render("ui_click.wav", 0.16, [
    ("tone", 1680, 0.22, 0.035, -3600),
    ("tone", 145, 0.13, 0.055, -420),
    ("noise", 0.035, 0.008),
    ("echo", 920, 0.025, 0.035, 0.035),
])
render("navigation.wav", 0.24, [
    ("tone", 760, 0.12, 0.075, 420),
    ("tone", 1120, 0.095, 0.075, -260),
    ("echo", 1120, 0.025, 0.075, 0.06),
])
render("theme_change.wav", 0.34, [
    ("tone", 520, 0.09, 0.15, 980),
    ("tone", 1040, 0.08, 0.12, 420),
    ("tone", 1560, 0.035, 0.09, -240),
    ("echo", 1560, 0.018, 0.15, 0.10),
])
render("notification.wav", 0.28, [
    ("tone", 1320, 0.11, 0.12, -180),
    ("tone", 1760, 0.055, 0.11, -240),
    ("echo", 1320, 0.025, 0.12, 0.08),
])
render("alert.wav", 0.30, [
    ("tone", 260, 0.11, 0.13, -180),
    ("tone", 390, 0.055, 0.10, -220),
    ("noise", 0.018, 0.012),
])
