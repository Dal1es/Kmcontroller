# KM Controller

A minimal iPadOS keyboard and mouse input tester built with SwiftUI and Apple's GameController framework.

## What it does

- Detects a connected physical keyboard through `GCKeyboard`.
- Displays keyboard key-change events while the app is open.
- Detects connected mice through `GCMouse`.
- Displays raw mouse movement deltas and left/right button states.
- Provides a local display-sensitivity control.

## Important limitations

This is an input tester, not a system-wide keymapper. An ordinary iPadOS app cannot inject touch events into another app, translate WASD into another game's virtual joystick, or force system-wide mouse pointer lock. The sensitivity control only changes the values displayed in this app. It does not modify another game's input.

## Build an unsigned IPA with GitHub Actions

1. Create a GitHub repository named `KMController`.
2. Add all files from this folder, preserving their paths:
   - `project.yml`
   - `Sources/KMControllerApp.swift`
   - `Sources/ContentView.swift`
   - `Sources/InputMonitor.swift`
   - `.github/workflows/build.yml`
   - `README.md` (optional)
3. Open the repository's **Actions** tab.
4. Select **Build KM Controller IPA**.
5. Press **Run workflow**. A push to `main` also starts a build.
6. When the workflow finishes, open its run page and download the `KM-Controller-unsigned-IPA` artifact.
7. The artifact is unsigned. Import it into a compatible sideloading app and sign it with your own Apple ID before installing.

## Technical notes

- Minimum deployment target: iOS/iPadOS 15.0.
- No special entitlements or privacy permissions are requested.
- Build runner: GitHub-hosted macOS 15.
