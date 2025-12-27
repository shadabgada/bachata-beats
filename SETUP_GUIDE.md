# Bachata Beats - Complete Setup Guide

## Quick Start (5 Minutes)

### Prerequisites

- macOS 14.0+ (Sonoma or later)
- Xcode 15.0+
- iOS device or simulator running iOS 16.0+
- Apple Developer Account (free tier OK)

### Step-by-Step Setup

#### 1. Create Xcode Project

```bash
# Navigate to project directory
cd D:\project-space\projects\bachata
```

**In Xcode:**

1. Launch Xcode
2. **File** → **New** → **Project**
3. Select **iOS** → **App**
4. Click **Next**

**Project Configuration:**
- Product Name: `BachataBeats`
- Team: Select your team
- Organization Identifier: `com.yourname` (or your preference)
- Bundle Identifier: `com.yourname.BachataBeats`
- Interface: **SwiftUI**
- Language: **Swift**
- Storage: **None** (we don't need Core Data)
- Include Tests: **YES**

5. Click **Next**
6. Save location: Navigate to `D:\project-space\projects\bachata\BachataBeats`
7. Click **Create**

#### 2. Remove Default Files

Xcode creates some default files we don't need:

1. In Project Navigator, **delete** these files:
   - `ContentView.swift` (we have our own MainView)
   - `BachataBeatsApp.swift` if created (we have our own version)
   - Any preview files

**Important**: When deleting, choose **"Move to Trash"** (not just remove references)

#### 3. Add Source Files

Now add all the source files we created:

1. In Project Navigator, **right-click** on the **"BachataBeats"** folder (blue icon)
2. Select **"Add Files to 'BachataBeats'..."**
3. Navigate to `D:\project-space\projects\bachata\BachataBeats\BachataBeats`
4. Select **all folders** inside (App, Domain, Data, Presentation, Core, Resources)
5. **IMPORTANT SETTINGS**:
   - ☑️ Copy items if needed: **UNCHECKED** (files are already in right place)
   - ⚫ Added folders: Select **"Create groups"**
   - ☑️ Add to targets: Check **BachataBeats**
6. Click **Add**

#### 4. Add Test Files

1. Right-click on **"BachataBeatsTests"** group in navigator
2. **"Add Files to 'BachataBeatsTests'..."**
3. Navigate to `D:\project-space\projects\bachata\BachataBeats\BachataBeatsTests`
4. Select all folders (Domain, DSP, BeatDetection, Mocks)
5. Settings:
   - Copy items: **UNCHECKED**
   - Create groups: **YES**
   - Add to targets: Check **BachataBeatsTests**
6. Click **Add**

#### 5. Configure Info.plist

1. In Project Navigator, locate `Resources/Info.plist`
2. Open it
3. Verify this key exists:
   - **Privacy - Microphone Usage Description**
   - Value: "Bachata Beats needs access to your microphone to detect beats in the music."

If missing, add it:
- Right-click in Info.plist → Add Row
- Key: `NSMicrophoneUsageDescription`
- Type: String
- Value: "Bachata Beats needs access to your microphone to detect beats in the music."

#### 6. Configure Build Settings

**Select Project → BachataBeats Target → Build Settings:**

Search for each setting and configure:

1. **iOS Deployment Target**
   - Set to: `16.0`

2. **Swift Language Version**
   - Set to: `Swift 5`

3. **Enable Strict Concurrency Checking**
   - Set to: `Complete`

4. **Other Swift Flags**
   - Add: `-enable-actor-data-race-checks`

#### 7. Link Frameworks

These should auto-link, but verify:

1. Select target → **General** tab
2. Scroll to **Frameworks, Libraries, and Embedded Content**
3. Verify these are present (if not, click + to add):
   - `AVFoundation.framework`
   - `Accelerate.framework`
   - `SwiftUI.framework` (should be automatic)
   - `Foundation.framework` (should be automatic)

#### 8. Configure Signing

1. Select target → **Signing & Capabilities** tab
2. **Automatically manage signing**: ✅ Checked
3. **Team**: Select your Apple Developer team
4. **Bundle Identifier**: Verify it's unique (e.g., `com.yourname.BachataBeats`)

#### 9. First Build

1. Select a simulator: **iPhone 15 Pro** or similar (iOS 16+)
2. **Product** → **Clean Build Folder** (Cmd+Shift+K)
3. **Product** → **Build** (Cmd+B)

**Expected result**: Build Succeeded ✅

**If build fails**:
- Check error messages in Issue Navigator
- Common issues:
  - Missing files: Re-add using steps 3-4
  - Signing issues: Check team selection
  - Swift version: Ensure Swift 5+

#### 10. Run Tests

1. **Product** → **Test** (Cmd+U)
2. Tests should run and pass ✅

**Test results you should see**:
- `FFTProcessorTests`: 4/4 passed
- `OnsetDetectorTests`: 3/3 passed

#### 11. Run on Simulator

1. **Product** → **Run** (Cmd+R)
2. App should launch with:
   - Purple gradient background
   - "Bachata Beats" title
   - Metrics display (showing 0s initially)
   - "Start Detection" button

**Note**: Simulator won't detect beats (no microphone). See next step for device testing.

#### 12. Run on Device (Recommended)

**For real beat detection, use a physical device:**

1. Connect iPhone via USB
2. Trust computer on iPhone if prompted
3. In Xcode, select your iPhone from device menu
4. **Product** → **Run**
5. If prompted on device:
   - Trust developer certificate
   - Grant microphone permission

**Test it:**
1. Tap **"Start Detection"**
2. Play bachata music (YouTube, Spotify, etc.)
3. Watch BPM lock on within 2 seconds
4. Observe phase indicator (8 circles, 4 & 8 highlighted for TAP)

---

## Troubleshooting

### Build Errors

#### Error: "No such module 'BachataBeats'"

**Solution**: The test target can't find the main module.

1. Select **BachataBeatsTests** target
2. **Build Settings** → Search "Import Paths"
3. Under "Swift Compiler - Search Paths":
   - Add `$(SRCROOT)/BachataBeats` to "Import Paths"

#### Error: "Cannot find 'Beat' in scope"

**Solution**: Test files can't access main app code.

1. Ensure all Swift files in `BachataBeats/` folder have:
   - Target Membership: **BachataBeats** ✅
2. In test files, use: `@testable import BachataBeats`

#### Error: "Undefined symbol: vDSP..."

**Solution**: Accelerate framework not linked.

1. Select target → **General**
2. **Frameworks** → Click **+**
3. Add `Accelerate.framework`

### Runtime Errors

#### Error: "Microphone permission denied"

**Solution**:
1. Delete app from device
2. Reinstall
3. When prompted, tap **"Allow"** for microphone

Or:
1. Settings → Privacy & Security → Microphone
2. Enable **BachataBeats**

#### App crashes on launch

**Solution**: Check console for error messages.

Common causes:
- Audio session configuration failed
- Missing Info.plist keys
- Device incompatibility (iOS < 16)

**Fix**:
1. Device → Settings → General → About
2. Ensure iOS version ≥ 16.0
3. Check Xcode console for specific error

#### BPM stays at 0

**Solution**:
1. Ensure microphone permission granted
2. Play music **loud enough** (check volume)
3. Verify music is bachata (120-140 BPM)
4. Wait 2-3 seconds for tempo lock

### Test Failures

#### FFTProcessor tests fail

**Solution**:
1. Verify `TestAudioGenerator.swift` is in test target
2. Check that Accelerate framework is linked
3. Run tests individually to isolate issue

---

## Project File Structure Verification

After setup, your Xcode project should look like this:

```
BachataBeats (project)
├── BachataBeats (group)
│   ├── App
│   │   ├── BachataBeatsApp.swift
│   │   └── DependencyContainer.swift
│   ├── Domain
│   │   ├── Entities
│   │   │   ├── Beat.swift
│   │   │   ├── AudioFrame.swift
│   │   │   └── BeatPattern.swift
│   │   ├── UseCases
│   │   │   └── DetectBeatsUseCase.swift
│   │   └── Interfaces
│   │       ├── BeatDetectorPort.swift
│   │       └── AudioCapturePort.swift
│   ├── Data
│   │   ├── Audio
│   │   │   ├── AVAudioCapture.swift
│   │   │   └── AudioSessionManager.swift
│   │   ├── DSP
│   │   │   ├── FFTProcessor.swift
│   │   │   ├── SpectralFluxAnalyzer.swift
│   │   │   ├── AdaptiveThreshold.swift
│   │   │   └── OnsetDetector.swift
│   │   ├── BeatDetection
│   │   │   ├── BachataBeatDetector.swift
│   │   │   ├── TempoTracker.swift
│   │   │   ├── PhaseLocker.swift
│   │   │   └── PatternMatcher.swift
│   │   ├── Configuration
│   │   │   └── BeatDetectorConfiguration.swift
│   │   └── Publishers
│   │       └── BeatEventPublisher.swift
│   ├── Presentation
│   │   ├── Views
│   │   │   ├── MainView.swift
│   │   │   ├── MetricsView.swift
│   │   │   └── ControlPanelView.swift
│   │   └── ViewModels
│   │       └── BeatDetectionViewModel.swift
│   └── Resources
│       └── Info.plist
├── BachataBeatsTests
│   ├── DSP
│   │   ├── FFTProcessorTests.swift
│   │   └── OnsetDetectorTests.swift
│   └── Mocks
│       └── TestAudioGenerator.swift
└── Products
    └── BachataBeats.app
```

---

## Testing the App

### Test Scenario 1: Quiet Room

**Setup**:
- Quiet environment
- Bluetooth speaker or phone speaker
- Bachata playlist ready

**Steps**:
1. Launch app on device
2. Tap "Start Detection"
3. Grant microphone permission
4. Play bachata song at medium volume

**Expected**:
- BPM locks on within 2 seconds
- BPM shows 120-140
- Confidence >80% (green)
- Latency <30ms (green)
- Phase circles light up in sequence
- Beats 4 & 8 have pink outline (TAP beats)

### Test Scenario 2: Noisy Environment

**Setup**:
- Background noise (TV, conversation, traffic)
- Music playing

**Steps**:
1. Start detection
2. Play bachata with background noise

**Expected**:
- BPM still detects correctly
- Confidence may drop to 60-80% (yellow)
- Latency still <30ms

**If fails**: Try adjusting volume or repositioning device closer to speaker

### Test Scenario 3: Tempo Changes

**Setup**:
- Find bachata songs with slight tempo variations
- Or play two different bachata songs back-to-back

**Steps**:
1. Start detection on first song (e.g., 125 BPM)
2. Wait for BPM lock
3. Switch to second song (e.g., 135 BPM)

**Expected**:
- BPM should adapt within 3-4 seconds
- Confidence may dip briefly during transition
- Phase may reset

---

## Performance Benchmarking

### Measure Latency

1. Run app on device
2. Start detection
3. Note latency value in UI

**Target**: <30ms (green indicator)
**Acceptable**: 30-50ms (yellow)
**Poor**: >50ms (red) - investigate

**If latency is high**:
- Close background apps
- Restart device
- Check audio session buffer duration in `AudioSessionManager.swift`

### Measure CPU Usage

1. Run app in Xcode
2. Open **Debug Navigator** (Cmd+7)
3. Select **CPU**
4. Start detection

**Target**: <25% average
**Acceptable**: 25-40%
**High**: >40% - profile with Instruments

### Measure Battery Drain

1. Fully charge device
2. Start detection
3. Let run for 1 hour with music
4. Check battery percentage

**Target**: <35% drain per hour (2.8+ hours total)
**Acceptable**: 35-50% drain per hour
**Poor**: >50% drain per hour

---

## Advanced: Sensitivity Tuning

To adjust detection sensitivity, modify `DependencyContainer.swift`:

```swift
// High sensitivity (quiet environments)
init(configuration: BeatDetectorConfiguration = .highSensitivity)

// Low sensitivity (loud clubs)
init(configuration: BeatDetectorConfiguration = .lowSensitivity)

// Default (balanced)
init(configuration: BeatDetectorConfiguration = .bachataDefault)
```

Or create custom configuration:

```swift
let customConfig = BeatDetectorConfiguration(
    fftSize: 2048,
    hopSize: 512,
    sampleRate: 44100.0,
    bassLowCut: 60.0,
    bassHighCut: 250.0,
    onsetThresholdMultiplier: 1.8,  // Adjust this (higher = less sensitive)
    onsetHistorySize: 100,
    minimumOnsetInterval: 0.2,
    bpmRange: 120...140,
    tempoHistorySize: 16,
    patternLength: 8,
    tapEnergyRatio: 1.2,
    noiseFloorEstimation: true,
    noiseSuppression: 0.3
)
```

---

## Next Steps

Now that the app is running:

1. **Test with various bachata tracks**:
   - Modern bachata
   - Traditional bachata
   - Live recordings

2. **Gather accuracy data**:
   - Create beat annotations (ground truth)
   - Compare detected vs actual beats
   - Calculate precision/recall

3. **Optimize if needed**:
   - Adjust sensitivity thresholds
   - Tune filter parameters
   - Profile with Instruments

4. **Add visualizations** (Phase 5):
   - Metal renderer
   - Neon pulse effect
   - Particle systems

---

## Support

If you encounter issues not covered here:

1. Check console output in Xcode (Cmd+Shift+Y)
2. Review error messages
3. Verify all setup steps completed
4. Try clean build (Cmd+Shift+K then Cmd+B)

---

**You're ready to detect some beats! 🎵💃🕺**
