# CursorLume

A lightweight native macOS menu bar app that replaces your system cursor with a customizable fake cursor overlay.

## What it does

CursorLume hides the native macOS cursor and draws a custom cursor on a transparent, always-on-top, click-through overlay that follows your real mouse position.

## Important reality check

macOS does **not** provide a clean public API to globally replace all system cursor shapes. CursorLume therefore uses a safe visual overlay approach. It does **not** modify system files, use private APIs, or patch cursor resources.

## Tech stack

- Swift 6
- SwiftUI (settings UI)
- AppKit (overlay windows, menu bar, cursor hiding)
- CoreGraphics (`CGDisplayHideCursor` / `CGDisplayShowCursor`)
- Sprite-sheet cursor rendering with hotspot support
- Swift Package Manager
- macOS 14+

## Project structure

```
CursorLume/
├── Package.swift
├── Sources/CursorForge/
│   ├── CursorLumeApp.swift
│   ├── AppDelegate.swift
│   ├── Core/
│   │   ├── AppState.swift
│   │   ├── CursorLumeController.swift
│   │   ├── CursorVisibilityManager.swift
│   │   ├── CursorRehideGuard.swift
│   │   ├── MouseTracker.swift
│   │   ├── DisplayManager.swift
│   │   ├── PermissionsManager.swift
│   │   └── HotkeyManager.swift
│   ├── Overlay/
│   │   ├── CursorOverlayWindow.swift
│   │   ├── CursorOverlayWindowController.swift
│   │   ├── CursorRendererView.swift
│   │   ├── SpriteSheetCursorRenderer.swift
│   │   └── CursorTrailRenderer.swift
│   ├── Themes/
│   │   ├── CursorTheme.swift
│   │   ├── CursorRenderSource.swift
│   │   ├── VectorCursorTheme.swift
│   │   ├── SpriteSheetCursorTheme.swift
│   │   ├── SpriteAnimationMode.swift
│   │   ├── SpriteSheetLoader.swift
│   │   ├── CursorThemeStore.swift
│   │   ├── BuiltInCursorThemes.swift
│   │   ├── BuiltInSpriteCursorThemes.swift
│   │   ├── OwletCursorThemes.swift
│   │   └── ColorHex.swift
│   ├── MenuBar/
│   │   └── MenuBarController.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   ├── ThemePickerView.swift
│   │   └── SafetyView.swift
│   └── Utilities/
│       ├── Logger.swift
│       └── GeometryUtils.swift
├── Resources/
│   └── Cursors/
│       ├── pixelCat.png
│       ├── sparkleWand.png
│       ├── pastelHeart.png
│       └── owlet/
│           ├── Owlet_Monster_Idle_4.png
│           ├── Owlet_Monster_Walk_6.png
│           ├── Owlet_Monster_Run_6.png
│           └── Owlet_Monster_Attack1_4.png
├── scripts/
│   ├── build-app.sh
│   ├── generate-cursor-assets.swift
│   ├── copy-owlet-assets.sh
│   └── Info.plist
├── Features.md
├── Architecture.md
├── KnownLimitations.md
└── todo.md
```

## Build and run

### Terminal

```bash
# Build the executable
swift build

# Run the app directly
swift run CursorLume

# Build a .app bundle
./scripts/build-app.sh

# Open the generated app bundle
open CursorLume.app
```

### Generate placeholder sprite sheets

```bash
./scripts/generate-cursor-assets.swift
```

This recreates the built-in placeholder PNG assets in `Resources/Cursors/`.

### Xcode

1. Open **Xcode**.
2. Choose **File > New > Project** and select **macOS App**.
3. Copy the contents of `Sources/CursorForge/` into the Xcode project.
4. Add `Resources/Cursors/` to the target's resources.
5. Add `scripts/Info.plist` entries to the target's Info settings:
   - `LSUIElement`: `YES`
   - `CFBundleIdentifier`: `com.cursorlume.app`
6. Build and run with **Cmd+R**.

> A future step is to migrate from Swift Package Manager to a full `.xcodeproj`. For now, `scripts/build-app.sh` packages the SPM binary into a launchable `.app` bundle.

## First-time use

1. Launch CursorLume.
2. A cursor icon appears in the menu bar.
3. Click it and choose **Enable CursorLume**.
4. The native cursor hides and the custom cursor follows your mouse.
5. To restore the native cursor, choose **Disable CursorLume** or **Emergency Restore Cursor**.

## Safety

- Cursor is restored when you disable CursorLume.
- Cursor is restored when you quit the app.
- Cursor is restored on termination (`applicationWillTerminate`).
- **Emergency Restore Cursor** menu item immediately restores the native cursor.
- The app does **not** hide the cursor automatically on first launch.

## What was implemented

- Menu bar app with enable/disable, theme selection, size selection, click effects toggle, settings, emergency restore, and quit.
- Transparent click-through overlay window per screen.
- Vector cursor renderer with arrow, dot, ring, and crosshair styles.
- Sprite-sheet cursor renderer with loop/ping-pong/once animation and hotspot support.
- Built-in vector themes: Classic White, Classic Black, Neon Blue, Neon Purple, Minimal Dot, Large Accessibility.
- Built-in sprite themes: Pixel Cat, Sparkle Wand, Pastel Heart (placeholder artwork).
- Timer-based mouse tracking using `NSEvent.mouseLocation`.
- Safe cursor visibility manager using `NSCursor` + `CGDisplay` APIs.
- Brief app activation before hiding cursor to ensure hide succeeds in a background menubar app.
- `CursorRehideGuard` that re-hides the official cursor after click/move events and a watchdog fallback.
- Multi-display support via one overlay per screen.
- SwiftUI settings window with persistence via UserDefaults.
- Optional click ripple effect and owlet click-to-attack animation.

## Known limitations

See [`KnownLimitations.md`](KnownLimitations.md).

## Roadmap

See [`todo.md`](todo.md) and [`Features.md`](Features.md).
