# CursorLume TODO

## Phase 1: Project Setup

- [x] Create project directory structure
- [x] Create planning documents
  - [x] `Features.md`
  - [x] `Architecture.md`
  - [x] `KnownLimitations.md`
  - [x] `todo.md`
- [x] Create Swift Package Manager project
  - [x] `Package.swift`
  - [x] macOS 14.0 platform
  - [x] AppKit + SwiftUI dependencies
- [x] Create app bundle packaging script
  - [x] `scripts/build-app.sh`
  - [x] `scripts/Info.plist`
- [x] Rename product/executable to CursorLume
- [ ] Create full Xcode project (future)
  - [ ] Import sources into `.xcodeproj`
  - [ ] Configure app target settings
  - [ ] Add app icon asset

## Phase 2: Menu Bar Shell

- [x] Create `CursorLumeApp.swift`
  - [x] SwiftUI `App` conformance
  - [x] Attach `AppDelegate`
  - [x] Configure SwiftUI `Settings` scene
- [x] Create `MenuBarController.swift`
  - [x] Initialize `NSStatusItem`
  - [x] Build menu items
    - [x] Enable CursorLume
    - [x] Disable CursorLume
    - [x] Choose Cursor Theme (submenu)
    - [x] Cursor Size (submenu)
    - [x] Click Effects toggle
    - [x] Open Settings
    - [x] Emergency Restore Cursor
    - [x] Quit
  - [x] Update menu item state dynamically
  - [x] Wire actions to controller

## Phase 3: Overlay Window Prototype

- [x] Create `CursorOverlayWindow.swift`
  - [x] Configure `NSWindow`
  - [x] Set transparent background
  - [x] Set `ignoresMouseEvents = true`
  - [x] Set `level = .screenSaver`
  - [x] Set collection behavior for Spaces/fullscreen
  - [x] Remove from Dock/activatable state
- [x] Create `CursorOverlayWindowController.swift`
  - [x] Manage one overlay per screen
  - [x] Create windows for each display
  - [x] Show/hide all overlays
  - [x] Handle display reconfiguration
- [ ] Test overlay appears above desktop and is click-through (manual)

## Phase 4: Cursor Renderer Prototype

- [x] Create `CursorRendererView.swift`
  - [x] Subclass `NSView`
  - [x] Draw arrow cursor using NSBezierPath
  - [x] Support multiple styles (arrow, dot, ring, crosshair)
  - [x] Apply fill, outline, shadow, glow
  - [x] Accept current mouse position
  - [x] Accept theme model
  - [x] Optimize drawRect to invalidate cursor region
- [x] Create `BuiltInCursorThemes.swift`
  - [x] Define presets
    - [x] Classic White
    - [x] Classic Black
    - [x] Neon Blue
    - [x] Neon Purple
    - [x] Minimal Dot
    - [x] Large Accessibility
- [ ] Verify cursor draws correctly on overlay (manual)

## Phase 5: Mouse Tracking

- [x] Create `MouseTracker.swift`
  - [x] Timer-based polling loop (~60Hz)
  - [x] Read `NSEvent.mouseLocation`
  - [x] Convert to screen-relative coordinates
  - [x] Publish position updates via Combine
  - [x] Stop/start with controller
- [x] Create `DisplayManager.swift`
  - [x] List screens
  - [x] Find screen containing point
  - [x] Handle screen configuration changes
  - [x] Convert coordinates
- [x] Wire tracker to renderer

## Phase 6: Hide/Show Native Cursor Manager

- [x] Rewrite `CursorVisibilityManager.swift`
  - [x] Single state flag `isHiddenByCursorLume`
  - [x] `hideSystemCursor()` using `NSCursor.hide()` + `CGDisplayHideCursor`
  - [x] `rehideSystemCursorAfterSystemReveal()` for post-click re-hide
  - [x] `showSystemCursor()` using `NSCursor.unhide()` + `CGDisplayShowCursor`
  - [x] `forceRestoreSystemCursor()` safety net
  - [x] Prevent repeated hide/unhide calls
  - [x] Log every call with reason
- [x] Create `CursorRehideGuard.swift`
  - [x] Local + global mouse event monitors
  - [x] Immediate + delayed re-hide after click
  - [x] Watchdog timer fallback
- [x] Integrate with `CursorLumeController`
  - [x] Hide on enable
  - [x] Re-hide guard started on enable
  - [x] Unhide on disable
  - [x] Unhide on quit
- [x] Brief app activation before hide to work around background-only restrictions
- [ ] Test balanced calls (manual)
- [ ] Test cursor stays hidden after clicks (manual)

## Phase 7: Emergency Restore

- [x] Add Emergency Restore Cursor menu item
- [x] Implement emergency action
  - [x] Stop re-hide guard
  - [x] Stop mouse tracking
  - [x] Close overlays
  - [x] Force restore native cursor
  - [x] Reset app state
  - [x] Audible feedback
- [x] Add local keyboard shortcut via menu item key equivalent
- [ ] Add global emergency keyboard shortcut (future)
- [ ] Add fallback timeout restore (future)

## Phase 8: Theme System

- [x] Create `CursorTheme.swift`
  - [x] Model struct wrapping `CursorRenderSource`
  - [x] Codable, Equatable, Identifiable
  - [x] Style enum
- [x] Create `CursorRenderSource.swift`
  - [x] `.vector(VectorCursorTheme)`
  - [x] `.spriteSheet(SpriteSheetCursorTheme)`
- [x] Create `VectorCursorTheme.swift`
- [x] Create `SpriteSheetCursorTheme.swift`
- [x] Create `SpriteAnimationMode.swift`
- [x] Create `CursorThemeStore.swift`
  - [x] Load built-in vector and sprite themes
  - [x] Save/load selected theme to UserDefaults
  - [x] Current theme publisher
- [x] Create `ColorHex.swift`
  - [x] Hex <-> NSColor conversion
- [x] Update renderer to use theme source

## Phase 9: Sprite Sheet Cursor System

- [x] Create `SpriteSheetLoader.swift`
  - [x] Load sprite sheet image from app bundle
  - [x] Cache by folder/name
  - [x] Log loaded paths and failures
- [x] Update `SpriteSheetCursorTheme.swift`
  - [x] Add `folderName` field
- [x] Create `SpriteSheetCursorRenderer.swift`
  - [x] Load via `SpriteSheetLoader`
  - [x] Crop current animation frame
  - [x] Draw with hotspot offset
  - [x] Support scale
  - [x] Time-based frame calculation
  - [x] Loop / ping-pong / once modes
  - [x] Crisp pixel-art rendering (`NSImageInterpolation.none`)
- [x] Add placeholder sprite themes
  - [x] Pixel Cat
  - [x] Sparkle Wand
  - [x] Pastel Heart
- [x] Generate placeholder PNG assets
  - [x] `Resources/Cursors/pixelCat.png`
  - [x] `Resources/Cursors/sparkleWand.png`
  - [x] `Resources/Cursors/pastelHeart.png`
- [x] Add owlet sprite themes
  - [x] Owlet Idle
  - [x] Owlet Walk
  - [x] Owlet Run
  - [x] Owlet Click
- [x] Copy owlet assets from root `owlet` folder to `Resources/Cursors/owlet`
- [x] Create `scripts/copy-owlet-assets.sh`
- [x] Wire sprite renderer into `CursorRendererView`
- [x] 60 Hz animation timer so sprites animate while mouse is still
- [x] Click-to-attack animation for owlet themes
- [ ] Verify frame cropping and hotspot alignment (manual)
- [ ] Replace placeholder art with production assets (future)

## Phase 10: Settings UI

- [x] Create `SettingsView.swift`
  - [x] Enable on launch toggle
  - [x] Theme picker (vector + sprite)
  - [x] Cursor size / scale slider
  - [x] Show click effect toggle
  - [x] Show cursor trail toggle
  - [x] Reduce motion toggle
  - [x] Emergency restore info
  - [x] Known limitations text
- [x] Create `ThemePickerView.swift`
- [x] Create `SafetyView.swift`
- [x] Persist settings to UserDefaults
- [x] Open settings from menu bar

## Phase 11: Click Effects

- [x] Add ripple rendering in `CursorRendererView`
- [x] Add global mouse down monitor
  - [x] Use `NSEvent.addGlobalMonitorForEvents`
  - [x] Handle permission limitations
- [x] Integrate with controller

## Phase 12: Multi-Display Support

- [x] Implement one overlay per screen
- [x] Handle display arrangement changes
- [ ] Test cursor transitions between screens (manual)
- [ ] Handle mixed scale factors (verify)

## Phase 13: Permission Handling

- [x] Create `PermissionsManager.swift`
  - [x] Check Input Monitoring/Accessibility permission
  - [x] Provide open System Settings helper
  - [x] Show explanatory UI
- [ ] Gate advanced features behind permissions (when global hotkey added)

## Phase 14: Polish

- [ ] App icon
- [ ] Smooth cursor movement interpolation
- [x] Reduce motion toggle wired
- [x] Logging added
- [ ] Onboarding/first-launch UI
- [x] Menu state updates
- [ ] Review memory usage

## Phase 15: Testing

### Manual Testing Checklist

- [ ] App launches from menu bar
- [ ] Enable CursorLume hides native cursor and shows fake cursor
- [ ] Fake cursor follows mouse smoothly
- [ ] Clicking anywhere does not leave official cursor visible
- [ ] Official cursor briefly flashing then re-hiding is acceptable
- [ ] Disable CursorLume restores native cursor
- [ ] Quit app restores native cursor
- [ ] Force quit behavior tested (best effort)
- [ ] Owlet sprite cursor displays and animates
- [ ] Owlet sprite hotspot aligns with real click point
- [ ] Owlet click-to-attack animation plays on click
- [ ] Multiple monitors show fake cursor on correct screen
- [ ] Fullscreen apps tested
- [ ] Mission Control tested
- [ ] Desktop switching tested
- [ ] Click-through does not block real clicks
- [ ] Emergency restore works
- [ ] Settings persist between launches
- [ ] Click effect appears and does not interfere

## Phase 16: Packaging

- [x] Build debug executable
- [x] Create `.app` bundle via script
- [ ] Build release scheme
- [ ] Notarize/sign if certificates available
- [ ] Create DMG or zip distribution
- [x] Write build instructions
- [x] Update README

## First Milestone Acceptance Criteria

- [x] Planning documents created
- [x] Menubar app builds
- [x] User can enable fake cursor
- [x] Native cursor hides
- [x] Fake cursor follows mouse
- [x] User can disable it
- [x] Native cursor returns
- [x] One default arrow theme works
