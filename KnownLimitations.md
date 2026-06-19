# CursorLume Known Limitations

CursorLume uses a safe visual overlay approach because macOS does not provide a public API to globally replace all system cursor shapes. The following limitations are inherent to this approach.

## Visual Limitations

- The system cursor may still appear briefly or in contexts where the overlay cannot draw:
  - Secure password dialogs
  - Login/unlock screens
  - System preferences requiring authentication
  - Screen Sharing / Remote Desktop sessions
  - Screen Time restrictions
  - Some fullscreen apps with custom window levels

- Cursor shape detection is limited. The app draws one custom shape and does not automatically adapt to text cursor, resize handles, pointer hand, etc.

- The fake cursor may have slightly higher latency than the native cursor, especially under load or on lower refresh rate displays.

## Cursor Hiding Limitations

- CursorLume is a background/accessory menubar app. To hide the cursor successfully, the app may briefly activate itself (`NSApp.activate(ignoringOtherApps: true)`). This is usually imperceptible but is documented here for transparency.
- `NSCursor.hide()` only reliably affects the cursor while the calling app is active. We pair it with `CGDisplayHideCursor`, which provides a global hide that persists until `CGDisplayShowCursor` is called.
- macOS/AppKit may reveal the official cursor after mouse down/up or movement while CursorLume is enabled. A `CursorRehideGuard` catches these events and re-hides the cursor. In rare cases a brief flash may still be visible.
- Some system contexts may force the cursor to reappear regardless of hide calls.

## Sprite Sheet Limitations

- Built-in sprite sheets are placeholder artwork. Replace them with production assets before shipping.
- Very large sprite sheets may increase memory usage; keep them small for the menu-bar use case.
- Hotspot values must be carefully tuned per asset so the click point matches the visual expectation.

## Compatibility Limitations

- Some games and 3D applications use custom rendering and may not display the overlay correctly.
- Fullscreen video players may create their own window levels that obscure the overlay.
- Mission Control, Exposé, and Spaces transitions may briefly show the native cursor.
- The overlay may not appear above certain system UI elements.

## Permission Limitations

- Global mouse event taps require Input Monitoring permission. Without it, click effects may not work reliably.
- The app does not require Accessibility permission for the MVP, but a future global emergency hotkey may need it.
- Sandbox-friendly, but App Store review policies for cursor utilities are uncertain.

## Multi-Display Limitations

- Display arrangement changes are detected, but may briefly misalign the overlay.
- Mixed DPI setups require careful coordinate conversion; edge cases exist.
- Cursor transitions between screens should be smooth but may flicker in rare cases.

## Safety

- Despite emergency restore features, force quitting the app or a system freeze could leave the cursor hidden in rare cases. A system restart or force-clicking the emergency menu item via keyboard will restore it.

## App Store

- This app may be rejected or require additional justification because it manipulates cursor visibility. The overlay-only, non-destructive approach is designed to minimize this risk, but approval is not guaranteed.
