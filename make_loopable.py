#!/usr/bin/env python3
"""WAV 파일들을 심리스 루프로 변환 (끝-처음 크로스페이드)"""

import numpy as np
import soundfile as sf
from pathlib import Path
import os

SRC = "audio"
DST = "audio_loop"
CROSSFADE_SEC = 2.0  # 크로스페이드 길이

os.makedirs(DST, exist_ok=True)

for path in Path(SRC).glob("*.wav"):
    data, sr = sf.read(path)
    fade_samples = int(CROSSFADE_SEC * sr)

    if data.ndim > 1:
        data = data[:, 0]  # mono

    total = len(data)
    if total < fade_samples * 2:
        print(f"⚠️ {path.name}: 너무 짧음, 그냥 복사")
        sf.write(f"{DST}/{path.name}", data, sr)
        continue

    # 크로스페이드: 끝부분 fade out + 처음부분 fade in
    fade_out = np.linspace(1, 0, fade_samples)
    fade_in  = np.linspace(0, 1, fade_samples)

    end_segment   = data[-fade_samples:] * fade_out
    start_segment = data[:fade_samples]  * fade_in

    blended = end_segment + start_segment

    # 결과: [처음~끝-fade] + [블렌드된 부분]
    loop = np.concatenate([data[:total - fade_samples], blended])

    sf.write(f"{DST}/{path.name}", loop, sr)
    print(f"✓ {path.name}")

print(f"\n🎵 완료 → {DST}/")
