# MusicGen + transformers: AI 오디오 생성 가이드

> **Apple Silicon (M1/M2/M3/M4) + Python + 무료**  
> 모델: `facebook/musicgen-small` (1.2GB)  
> 프로젝트: 귀문록  
> 날짜: 2026-06-14

---

## 1. 개요

Meta의 **MusicGen**을 HuggingFace `transformers`로 로컬에서 실행하여 BGM과 효과음을 생성.

### 특징
| 항목 | 값 |
|------|-----|
| 모델 | `facebook/musicgen-small` (1.2GB) |
| 프레임워크 | `transformers` + `torch` |
| 가속 | Apple MPS (Metal Performance Shaders) |
| 메모리 | ~3-4GB (small 모델 기준) |
| 속도 | ~30-60초/30초 클립 (M4, small) |
| 비용 | **무료** (로컬 실행) |
| 출력 | WAV (32kHz mono) |

### 모델 크기별 비교
| 모델 | 다운로드 | 메모리 | 품질 | M4 16GB |
|------|---------|--------|------|---------|
| `musicgen-small` | 1.2GB | ~3GB | ★★★ | ✅ 추천 |
| `musicgen-medium` | 3.4GB | ~6GB | ★★★★ | ⚠️ 가능 |
| `musicgen-large` | 7GB+ | ~12GB | ★★★★★ | ❌ 빡빡함 |

---

## 2. 설치

```bash
# 글로벌 패키지 설치
pip install soundfile scipy
# transformers, torch는 SDXL 세팅 때 이미 설치됨
```

---

## 3. 기본 사용법

```python
import torch
import soundfile as sf
from transformers import AutoProcessor, MusicgenForConditionalGeneration

# 모델 로드 (최초 1회 다운로드 ~1.2GB)
# MPS 자동 사용
processor = AutoProcessor.from_pretrained("facebook/musicgen-small")
model = MusicgenForConditionalGeneration.from_pretrained(
    "facebook/musicgen-small",
    torch_dtype=torch.float16,
)
model = model.to("mps")

# BGM 생성
inputs = processor(
    text=["dark ambient horror background music, Korean traditional instruments, slow tempo"],
    padding=True,
    return_tensors="pt",
).to("mps")

with torch.no_grad():
    audio = model.generate(
        **inputs,
        max_new_tokens=512,       # 길이 (512 ≈ 10초, 1500 ≈ 30초)
        do_sample=True,
        guidance_scale=3.0,       # 프롬프트 충실도 (1~5)
        temperature=1.0,
    )

# 저장 (32kHz mono WAV)
sf.write("bgm.wav", audio[0, 0].cpu().numpy(), 32000)
```

---

## 4. 길이별 토큰

MusicGen은 50 tokens/sec 기준:

| 토큰 | 길이 |
|------|------|
| 256 | ~5초 |
| 512 | ~10초 |
| 768 | ~15초 |
| 1024 | ~20초 |
| 1536 | ~30초 (기본 max) |

---

## 5. 프롬프트 엔지니어링

### BGM용 템플릿
```
[장르] background music, [악기], [분위기], [템포], loopable
```

### 효과음용 템플릿
```
single [효과음 설명] sound effect, short, clean, isolated
```

### 귀문록 테마별 프롬프트 예시

| 용도 | 프롬프트 |
|------|---------|
| 마을 BGM | "peaceful Korean traditional village music, gayageum and daegeum, calm ambient" |
| 전투 BGM | "intense dark fantasy combat music, Korean drums, fast tempo, epic" |
| 폐교 BGM | "eerie abandoned school ambient, creepy piano, wind sounds, horror" |
| 암흑림 BGM | "dark forest ambient, low drones, occasional bell, mysterious" |
| 귀신사찰 BGM | "haunted temple music, Buddhist chanting, low gong, supernatural" |
| 보스전 BGM | "epic boss fight music, intense Korean percussion, dramatic, powerful" |
| 부적 발사 | "paper fluttering whoosh sound effect, short, crisp" |
| 검 휘두름 | "sword slash swing sound effect, sharp, metallic, short" |
| 귀신 비명 | "ghost wail scream sound effect, eerie, horror, short" |
| 종소리 | "Korean temple bell ring sound effect, bronze, resonant, single hit" |

---

## 6. MPS 메모리 최적화

```python
# float16 사용 (기본)
torch_dtype=torch.float16

# 생성 후 캐시 정리
import gc
gc.collect()
torch.mps.empty_cache()

# 짧은 클립으로 메모리 절약
max_new_tokens=256  # 5초면 효과음 충분

# 모델 CPU 오프로드 (필요시)
model = model.to("cpu")  # 생성 후 cpu로 내리기
```

---

## 7. 배치 생성 예시

```python
TRACKS = {
    "bgm_village": "peaceful Korean traditional village music, calm ambient, gayageum",
    "bgm_combat": "intense dark fantasy combat music, fast Korean drums, epic",
    "bgm_boss": "epic boss battle music, powerful Korean percussion, dramatic",
    "sfx_sword": "single sword slash sound effect, sharp metallic, short",
    "sfx_talisman": "paper flutter whoosh sound effect, crisp, short",
    "sfx_ghost": "ghost wail scream sound effect, eerie, short",
    "sfx_bell": "Korean temple bell single ring, bronze resonant, short",
    "sfx_hit": "impact hit damage sound effect, punchy, short",
}

for name, prompt in TRACKS.items():
    is_sfx = name.startswith("sfx_")
    tokens = 256 if is_sfx else 768  # 효과음 5초, BGM 15초

    inputs = processor(text=[prompt], padding=True, return_tensors="pt").to("mps")
    with torch.no_grad():
        audio = model.generate(**inputs, max_new_tokens=tokens,
                               do_sample=True, guidance_scale=3.0)
    
    sf.write(f"audio/{name}.wav", audio[0, 0].cpu().numpy(), 32000)
    print(f"✓ {name}.wav")
    
    gc.collect()
    torch.mps.empty_cache()
```

---

## 8. Godot 연동

생성된 WAV 파일을 Godot 프로젝트의 오디오 경로에 넣고:

```
assets/audio/bgm_village.wav
assets/audio/sfx_sword.wav
```

Godot는 WAV를 자동으로 임포트합니다. AudioStreamPlayer로 재생:

```gdscript
var bgm = load("res://assets/audio/bgm_village.wav")
var player = AudioStreamPlayer.new()
player.stream = bgm
player.play()
```

---

## 9. 다른 프로젝트에서 재사용

1. 이 가이드의 `generate_musicgen_audio.py`를 복사
2. `OUTPUT_DIR` 경로 수정
3. `TRACKS` 딕셔너리에 원하는 오디오 정의
4. 실행: `python generate_musicgen_audio.py`

---

## 10. 트러블슈팅

| 문제 | 해결 |
|------|------|
| 메모리 부족 (OOM) | `musicgen-small` 사용, `max_new_tokens` 256으로 |
| MPS fallback warning | 무시 가능 (autocast warning) |
| 생성 속도 느림 | `max_new_tokens` 줄이기, small 모델 확인 |
| 소리 품질 낮음 | `guidance_scale` 3→4, temperature 0.8 |
| WAV 재생 안됨 | 32kHz mono 확인, VLC 등으로 테스트 |
