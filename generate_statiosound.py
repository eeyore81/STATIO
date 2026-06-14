#!/usr/bin/env python3
"""STATIO BGM - 15s x 12 tracks, MPS + CPU offload, seamless loop prompts"""

import os, gc, torch, soundfile as sf
from transformers import AutoProcessor, MusicgenForConditionalGeneration

OUT = "audio"
MODEL = "facebook/musicgen-small"
TOKENS = 768; SR = 32000

TRACKS = {
    "clear_paper":   "minimal piano notes, bright clean ambient, gentle typing rhythm, blank paper, airy spacious, seamless loop",
    "clear_marimba": "soft marimba melody, light ambient, focused atmosphere, clean pure tone, organized, seamless loop",
    "clear_morning": "gentle acoustic arpeggio, morning sunlight, fresh start, simple repetitive, peaceful clarity, seamless loop",

    "focus_drone":     "deep dark ambient drone, steady low pulse, no melody, total concentration, cave silence, seamless loop",
    "focus_pulse":     "minimal electronic pulse, deep bass, hypnotic steady rhythm, dark room late night, seamless loop",
    "focus_heartbeat": "dark ambient subtle heartbeat, deep concentration, isolated quiet, sonar ping, seamless loop",

    "rest_lullaby": "warm soft piano lullaby, gentle ambient pad, healing comfort, cozy distant rain, slow breathing, seamless loop",
    "rest_breeze":  "acoustic guitar gentle strum, warm summer breeze, peaceful afternoon, sunlight leaves, calm, seamless loop",
    "rest_spa":     "soft warm synth pad, slow breathing, spa healing, comfortable silence, gentle warmth, seamless loop",

    "observe_cosmos":      "ethereal floating ambient, deep space drone, stars twinkling, weightless meditation, cosmic dust, seamless loop",
    "observe_singingbowl": "distant singing bowl resonance, vast empty space, temple in sky, pure tone decay, timeless, seamless loop",
    "observe_nebula":      "ambient drone subtle shimmer, nebula colors, infinite space, watching thoughts drift, purple void, seamless loop",
}

EMOJI = {"clear":"🧹","focus":"⚡","rest":"🌿","observe":"🧘"}
os.makedirs(OUT, exist_ok=True)

print("Model load...")
p = AutoProcessor.from_pretrained(MODEL)
m = MusicgenForConditionalGeneration.from_pretrained(MODEL, torch_dtype=torch.float16)
print("Ready\n")

for i, (name, prompt) in enumerate(TRACKS.items(), 1):
    mode = name.split("_")[0]
    print(f"[{i}/12] {EMOJI[mode]} {name} ...", end=" ", flush=True)
    m = m.to("mps")
    inp = p(text=[prompt], padding=True, return_tensors="pt").to("mps")
    with torch.no_grad():
        audio = m.generate(**inp, max_new_tokens=TOKENS, do_sample=True, guidance_scale=3.0, temperature=1.0)
    sf.write(f"{OUT}/{name}.wav", audio[0,0].cpu().float().numpy(), SR)
    m = m.to("cpu")
    del inp, audio; gc.collect(); torch.mps.empty_cache()
    print("OK")

print(f"\nDone -> {OUT}/")
