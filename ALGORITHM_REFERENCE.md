# Bachata Beats - Algorithm Reference

## Overview

This document provides technical details about the beat detection algorithms used in Bachata Beats.

## DSP Pipeline Architecture

```
Audio Input (44.1 kHz, mono)
          ↓
    [2048-sample buffer]
          ↓
    Hann Window (reduce spectral leakage)
          ↓
    FFT (vDSP, 2048 points)
          ↓
    Magnitude Spectrum (1024 bins)
          ↓
    Bass Bandpass (60-250 Hz, bins 3-12)
          ↓
    Spectral Flux (half-wave rectified)
          ↓
    Adaptive Threshold (median + MAD)
          ↓
    Peak Picking (onset detection)
          ↓
    Tempo Estimation (median IOI)
          ↓
    Phase Alignment (1-8 beat pattern)
          ↓
    Pattern Validation (TAP energy check)
          ↓
    Beat Event Output
```

## Core Algorithms

### 1. Fast Fourier Transform (FFT)

**Implementation**: Accelerate framework's `vDSP_DFT_Execute`

**Parameters**:
- Frame size: 2048 samples
- Window: Hann (normalized)
- Overlap: 75% (hop size 512)

**Frequency Resolution**:
```
Δf = sample_rate / frame_size
   = 44100 Hz / 2048
   = 21.5 Hz per bin
```

**Latency Contribution**:
```
Frame duration = 2048 / 44100 = 46.4 ms
Hop duration = 512 / 44100 = 11.6 ms
Expected latency ≈ 11.6 ms
```

### 2. Spectral Flux

**Purpose**: Detect sudden energy increases (onsets)

**Formula**:
```
flux(n) = Σ H(X(n, k) - X(n-1, k))
          k∈bass_range

where H(x) = x if x > 0, else 0  (half-wave rectification)
```

**Bass Range**:
- Low: 60 Hz → bin 3
- High: 250 Hz → bin 12
- Total: 10 bins

**Why Bass Range?**
- Bachata kick drum fundamental: 80-120 Hz
- Harmonics extend to ~250 Hz
- Reduces influence of vocals/melody

### 3. Adaptive Threshold

**Purpose**: Robust onset detection in varying environments

**Algorithm**: Median + Median Absolute Deviation (MAD)

```
threshold = median(history) + δ * MAD(history)

where:
  MAD = median(|flux_i - median(history)|)
  δ = multiplier (default 1.5)
```

**Advantages**:
- Robust to outliers (vs mean + std)
- Adapts to ambient noise level
- Maintains sensitivity with loud music

**History Size**: 100 frames (~2 seconds)

### 4. Onset Detection

**Peak Picking with Debouncing**:

```
is_onset = (flux > threshold) AND (time - last_onset > min_interval)

where:
  min_interval = 0.2 seconds (prevents double triggers)
```

**Minimum Interval Justification**:
```
Max BPM = 140
Min interval = 60/140 = 0.428 seconds

With safety margin: 0.2 seconds
Allows up to 300 BPM (well above bachata range)
```

### 5. Tempo Tracking

**Inter-Onset Interval (IOI) Analysis**:

```
IOI_i = onset_time_i - onset_time_{i-1}
BPM = 60 / median(IOI history)
```

**Why Median?**
- Robust to false positives (spurious onsets)
- Handles occasional missed beats
- More stable than mean

**Beat Multiple Correction**:

If estimated BPM falls outside 120-140 range:
```
candidates = [BPM, BPM/2, BPM*2, BPM/3, BPM*3]
selected = closest_to(130, candidates ∩ [120, 140])
```

Handles:
- Double-time detection (detect 260 → correct to 130)
- Half-time detection (detect 65 → correct to 130)
- Triplet patterns (detect 195 → correct to 130)

### 6. Phase Locking

**Determines position in 8-beat pattern**: 1-2-3-TAP, 5-6-7-TAP

**Algorithm**:

```
expected_interval = 60 / BPM
time_since_last = current_time - last_beat_time

if 0.8 * expected ≤ time_since_last ≤ 1.2 * expected:
    // Normal progression
    phase = (phase % 8) + 1
else if time_since_last > 1.2 * expected:
    // Missed beat(s)
    missed = round(time_since_last / expected)
    phase = ((phase + missed - 1) % 8) + 1
else:
    // Too soon - ignore (likely false positive)
    phase = phase  (unchanged)
```

**Tolerance**: ±20% of expected interval
- Handles slight tempo variations
- Accommodates live music imperfections

### 7. Pattern Matching

**Validates bachata structure**: TAP beats (4, 8) should be stronger

**Energy Ratio Check**:

```
avg_tap_energy = mean(energy of beats 4 and 8)
avg_regular_energy = mean(energy of beats 1,2,3,5,6,7)

pattern_confidence = 1 - |actual_ratio - expected_ratio| / expected_ratio

where:
  actual_ratio = avg_tap_energy / avg_regular_energy
  expected_ratio = 1.2 (TAPs are 20% stronger)
```

**Uses**:
- Pattern confidence >0.5: likely correct phase
- Pattern confidence <0.5: possible phase misalignment

## Confidence Calculation

**Multi-Factor Confidence Score**:

```
confidence = 0.3 * flux_conf + 0.2 * tempo_conf + 0.2 * bpm_conf + 0.3 * pattern_conf

where:
  flux_conf = min(flux / 1000, 1.0)
  tempo_conf = tempo_stability (0-1)
  bpm_conf = 1.0 if BPM in [120,140] else 0.5
  pattern_conf = pattern_matching_score (0-1)
```

**Interpretation**:
- >0.8: High confidence (green) - reliable detection
- 0.5-0.8: Medium (yellow) - acceptable but monitor
- <0.5: Low (red) - unreliable, may need adjustment

## Performance Optimizations

### 1. Accelerate Framework

**Why vDSP over custom FFT?**
- Hand-optimized ARM assembly (NEON SIMD)
- 10-100x faster than naive implementation
- Hardware-accelerated on Apple Silicon

**Benchmarks** (iPhone 14, 2048-point FFT):
- vDSP: ~0.5 ms
- FFTW: ~2 ms
- Naive DFT: ~500 ms

### 2. Pre-Allocated Buffers

**Memory Management**:
```swift
// Allocated once in init
private var realBuffer: [Float]
private var imagBuffer: [Float]
private var magnitudes: [Float]
private var window: [Float]  // Hann window pre-computed
```

**Benefit**: Zero allocations in audio callback (prevents latency spikes)

### 3. Swift Actors

**Thread Safety Without Locks**:
```swift
actor FFTProcessor {
    // All mutable state isolated
    // Compiler enforces safe access
}
```

**Advantages**:
- No manual locking (no deadlocks)
- Concurrent access serialized automatically
- Low overhead (vs NSLock, dispatch barriers)

### 4. Sliding Window

**Pattern matcher uses fixed-size buffer**:
```swift
if currentPattern.count > patternLength {
    currentPattern.removeFirst()  // O(n) but n=8 (negligible)
}
```

**Memory**: Constant (8 beats max)

## Parameter Tuning Guide

### Sensitivity Adjustment

**onsetThresholdMultiplier** (default: 1.5)

```
Lower (1.0-1.3):
  ✅ More sensitive (detects subtle beats)
  ❌ More false positives in noise

Higher (1.8-2.5):
  ✅ Fewer false positives
  ❌ May miss quiet beats
```

**Recommendation**:
- Quiet room: 1.2-1.4
- Normal: 1.5
- Loud club: 1.8-2.2

### Latency vs Accuracy

**FFT Size** (default: 2048)

```
Smaller (1024):
  ✅ Lower latency (5.8 ms)
  ❌ Lower frequency resolution (42 Hz/bin)

Larger (4096):
  ✅ Higher frequency resolution (10.7 Hz/bin)
  ❌ Higher latency (23.2 ms)
```

**Recommendation**: 2048 (optimal for bachata bass range)

### Tempo Stability

**tempoHistorySize** (default: 16 beats)

```
Smaller (8):
  ✅ Faster adaptation to tempo changes
  ❌ Less stable (sensitive to outliers)

Larger (32):
  ✅ More stable BPM estimate
  ❌ Slower adaptation
```

**Recommendation**:
- Live music (variable tempo): 8-12
- Recorded music: 16-20

## Expected Accuracy

### Ideal Conditions (Quiet Room, Clear Bachata)

- **Onset Detection**: >98% F-score
- **Tempo Accuracy**: ±1 BPM
- **Phase Accuracy**: >95% correct
- **Latency**: 15-25 ms

### Challenging Conditions (Club, 80dB Ambient)

- **Onset Detection**: 85-95% F-score
- **Tempo Accuracy**: ±2-3 BPM
- **Phase Accuracy**: 80-90% correct
- **Latency**: 20-30 ms

### Failure Modes

**When Detection Fails**:

1. **Non-bachata music**:
   - BPM outside 120-140 range
   - Irregular rhythm (not 4/4)

2. **Extreme noise**:
   - SNR < 0 dB (music quieter than noise)
   - Solution: Increase threshold multiplier

3. **Multiple simultaneous sources**:
   - Two songs playing at once
   - Polyrhythmic music

4. **Very quiet music**:
   - Volume too low to overcome noise floor
   - Solution: Increase music volume

## Scientific Validation

### Ground Truth Annotation Format

```json
{
  "file": "modern_bachata_1.m4a",
  "bpm": 128.5,
  "beats": [
    {"timestamp": 0.467, "phase": 1},
    {"timestamp": 0.935, "phase": 2},
    ...
  ]
}
```

### Accuracy Metrics

**Precision**: What % of detected beats are real?
```
P = TP / (TP + FP)
```

**Recall**: What % of real beats are detected?
```
R = TP / (TP + FN)
```

**F-Score**: Harmonic mean of P and R
```
F = 2PR / (P + R)
```

**Tolerance**: Beat within ±70ms of ground truth counts as TP

### Target Metrics (for App Store launch)

- F-Score (quiet): >0.95
- F-Score (club): >0.90
- Latency: <30ms
- CPU: <25%
- Battery: >2 hours continuous use

## References

### Academic Papers

1. **Spectral Flux**:
   - Dixon, S. (2006). "Onset detection revisited"
   - DAFX 2006

2. **Tempo Tracking**:
   - Percival, G., & Tzanetakis, G. (2014). "Streamlined tempo estimation based on autocorrelation and cross-correlation"
   - Computer Music Journal

3. **Adaptive Thresholding**:
   - Bello et al. (2005). "A tutorial on onset detection in music signals"
   - IEEE Transactions on Speech and Audio Processing

### Apple Documentation

- vDSP Reference: https://developer.apple.com/documentation/accelerate/vdsp
- AVAudioEngine: https://developer.apple.com/documentation/avfaudio/avaudioengine
- Swift Concurrency: https://docs.swift.org/swift-book/LanguageGuide/Concurrency.html

---

**Algorithm Version**: 1.0.0
**Last Updated**: 2025-01-XX
**Author**: Bachata Beats Team
