# CursorLume Architecture

## App Architecture

CursorLume is a native macOS menu bar app built with Swift, SwiftUI, and AppKit. It uses a lightweight service-oriented architecture with a central controller coordinating overlay rendering, mouse tracking, and cursor visibility.

```
CursorLumeApp (App + Scene)
  └── AppDelegate
        └── CursorLumeController (singleton / main coordinator)
              ├── CursorVisibilityManager
              ├── CursorRehideGuard
              ├── MouseTracker
              ├── DisplayManager
              ├── PermissionsManager
              ├── HotkeyManager
              ├── CursorThemeStore
              └── CursorOverlayWindowController
                    └── CursorOverlayWindow + CursorRendererView
                          └── VectorCursorRenderer | SpriteSheetCursorRenderer
```

## Service Breakdown

| File | Responsibility |
|------|----------------|
| `CursorLumeController` | Central enable/disable coordinator, owns overlay windows and tracker |
| `CursorVisibilityManager` | Tracks hide/unhide state, prevents unbalanced cursor hide/show calls |
| `CursorRehideGuard` | Re-hides the official cursor after macOS reveals it on click/move events |
| `MouseTracker` | Polls `NSEvent.mouseLocation`, publishes position updates via Combine |
| `DisplayManager` | Detects screens, converts coordinates, handles display changes |
| `PermissionsManager` | Detects Input Monitoring/Accessibility permission if using CGEventTap |
| `HotkeyManager` | Registers local/global emergency restore shortcut |
| `CursorThemeStore` | Loads/saves themes, manages built-in presets (vector and sprite) |
| `CursorOverlayWindowController` | Creates and manages per-screen overlay windows |
| `SpriteSheetLoader` | Loads and caches sprite sheet PNGs from the app bundle |
| `SpriteSheetCursorRenderer` | Crops and draws the active frame of a sprite-sheet cursor |

## Overlay Window Design

Each screen gets its own `NSWindow` covering that screen's full frame. This is more stable than a single virtual window spanning all displays.

Window configuration:
- `isOpaque = false`
- `backgroundColor = .clear`
- `ignoresMouseEvents = true`
- `level = .screenSaver`
- `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]`
- `hasShadow = false`
- Not activatable, does not appear in Dock

The overlay contains a single `NSView` (`CursorRendererView`) that draws the cursor at the current mouse position relative to that screen.

## Cursor Visibility Design

`CursorVisibilityManager` is the only component that calls cursor visibility APIs. It uses both AppKit and CoreGraphics:
- `NSCursor.hide()` and `NSCursor.unhide()`
- `CGDisplayHideCursor(CGMainDisplayID())` and `CGDisplayShowCursor(CGMainDisplayID())`

It tracks whether CursorLume itself hid the cursor so it never makes unbalanced hide/unhide calls. The cursor is restored on disable, quit, termination, and emergency restore.

Because CursorLume runs as a background/accessory menubar app, `NSCursor.hide()` may not take effect until the app is briefly activated. `CursorLumeController.enable()` therefore calls `NSApp.activate(ignoringOtherApps: true)` before hiding, then hides the cursor on the next run-loop tick. `CGDisplayHideCursor` provides a global hide that persists while CursorLume is enabled.

A separate `CursorRehideGuard` listens for global and local mouse events while CursorLume is enabled. macOS/AppKit sometimes reveals the official cursor after mouse down/up or movement; the guard immediately re-hides it (with a short delayed second call as insurance). A low-frequency watchdog timer provides a final fallback.

## Mouse Tracking Design

MVP uses a `Timer`-based poll of `NSEvent.mouseLocation` at ~60 Hz. Position updates are published via Combine (`PassthroughSubject`).

The renderer receives position updates and calls `setNeedsDisplay` on the overlay view. A display link or high-resolution timer could replace this later.

## Multiple Display Strategy

Decision: **One overlay window per screen.**

Rationale:
- Simpler coordinate math
- Better handling of different screen scales and arrangements
- Avoids giant virtual window spanning disjoint display bounds
- Easier to manage show/hide per screen

When the mouse moves, each overlay window's renderer receives the global mouse position and draws only if the cursor is on that screen (or near the edge for overlap).

## Sprite Sheet Cursor System

Themes are modeled as `CursorTheme` with a `CursorRenderSource` enum:
- `.vector(VectorCursorTheme)` — procedurally drawn shapes
- `.spriteSheet(SpriteSheetCursorTheme)` — PNG sprite-sheet cursors

`SpriteSheetCursorTheme` defines:
- `folderName` — resource subdirectory (e.g. `Cursors/owlet`)
- `imageName` — resource name
- `frameWidth`, `frameHeight`, `frameCount`, `framesPerSecond`
- `hotspotX`, `hotspotY` — click-point offset within the sprite
- `scale` — display scale multiplier
- `animationMode` — loop, ping-pong, or once

`SpriteSheetLoader` caches loaded `NSImage` instances by folder/name so sheets are not reloaded every frame.

`SpriteSheetCursorRenderer` uses the cached image, calculates the active frame from elapsed time, crops it, and draws it so the hotspot aligns with the real mouse position. The renderer uses `NSImageInterpolation.none` to keep pixel art crisp.

`CursorRendererView` keeps a 60 Hz animation timer so sprites animate even when the mouse is still. It also supports a temporary click animation: when the user clicks while an owlet theme is active, the renderer briefly switches to the owlet attack sheet and then returns to the selected theme.

Sprite assets live in `Resources/Cursors/` (and `Resources/Cursors/owlet/`) and are copied into the app bundle at build time.

## Permissions Strategy

MVP avoids permissions where possible:
- `NSEvent.mouseLocation` requires no permission
- `NSEvent.addGlobalMonitorForEvents` works for observing (not intercepting) events without Input Monitoring in many cases, but global monitoring for mouse down may require it depending on macOS version
- If `CGEventTap` is added later, Input Monitoring permission is required

`PermissionsManager` checks accessibility trust status and provides UI to open System Settings.

## Crash/Quit Safety Strategy

- `CursorLumeController.disable()` is called from `applicationWillTerminate`
- `CursorVisibilityManager.forceRestoreSystemCursor()` is called as a final safety net
- Overlay windows are released on disable
- Local emergency shortcut implemented as menu item first
- Optional global shortcut added later with permission gate
