# CursorLume Features

## MVP Features (Current Focus)

- [x] Native macOS menu bar app
- [x] Enable/disable CursorLume from menu bar
- [x] Transparent always-on-top click-through overlay window
- [x] Vector-drawn fake cursor that follows real mouse position
- [x] Sprite-sheet animated fake cursor support
- [x] Safe native cursor hide/show manager using AppKit + CoreGraphics
- [x] Brief app activation before hiding cursor to ensure hide succeeds
- [x] Cursor re-hide guard that keeps the official cursor invisible after clicks and movement
- [x] Multiple display support via one overlay per screen
- [x] Basic mouse tracking using `NSEvent.mouseLocation`
- [x] Emergency restore cursor menu item
- [x] Quit safety: restore cursor and close overlays
- [x] Basic settings window (SwiftUI)
- [x] Built-in vector cursor themes (Classic White, Classic Black, Neon Blue, Neon Purple, Minimal Dot, Large Accessibility)
- [x] Built-in placeholder sprite cursor themes (Pixel Cat, Sparkle Wand, Pastel Heart)
- [x] Bundled owlet animated sprite cursor themes (Idle, Walk, Run, Click)
- [x] Temporary click-to-attack animation for owlet themes
- [x] Theme model with style, size, color, outline, shadow, glow
- [x] Sprite sheet model with frame size, count, fps, hotspot, scale, animation mode
- [x] UserDefaults persistence for settings
- [x] Optional click ripple effect
- [x] Reduce motion mode

## Post-MVP Features

- [ ] Global emergency keyboard shortcut (`Cmd + Opt + Ctrl + Esc`)
- [ ] Custom cursor image / sprite sheet import
- [ ] Cursor trail effect
- [ ] Better mouse tracking via `CGEventTap`
- [ ] Per-app enable/disable rules
- [ ] Cursor size hotkeys
- [ ] Login item / launch at startup
- [ ] Cursor highlight / locator effect
- [ ] More built-in themes
- [ ] Export/import theme presets
- [ ] Production-quality sprite assets

## Paid/Pro Features (Future Consideration)

- [ ] Advanced cursor editor
- [ ] Animated cursor themes
- [ ] Sound effects on click
- [ ] Cloud theme library
- [ ] Team/enterprise deployment

## Known Hard Problems

- macOS has no public API to globally replace all system cursor shapes
- System cursor may reappear in secure contexts (login, password dialogs, Screen Sharing, Screen Time)
- Fullscreen apps and Spaces behavior varies
- Cursor latency vs. native cursor
- Hiding cursor globally while preserving usability
- Global event taps require Input Monitoring permission
- App Store review uncertainty for cursor-hiding utilities

## App Store Considerations

- Avoid private APIs
- Avoid modifying system files or resources
- Clearly explain why Input Monitoring permission is requested if used
- Provide easy restore cursor mechanism
- May require sandboxing considerations for overlay window level
