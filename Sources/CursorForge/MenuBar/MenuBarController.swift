import AppKit
import Combine
import SwiftUI

@MainActor
final class MenuBarController: NSObject {
    private var statusItem: NSStatusItem?
    private var cancellables = Set<AnyCancellable>()

    private let controller = CursorLumeController.shared
    private let themeStore = CursorThemeStore.shared
    private let settings = AppSettings.shared

    override init() {
        super.init()
        setupStatusItem()
        bindStateChanges()
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = createMenuIcon()
        item.button?.imagePosition = .imageLeft
        item.menu = buildMenu()
        self.statusItem = item
    }

    private func bindStateChanges() {
        controller.$isEnabled
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshMenu()
            }
            .store(in: &cancellables)

        themeStore.$currentTheme
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshMenu()
            }
            .store(in: &cancellables)
    }

    private func buildMenu() -> NSMenu {
        let menu = NSMenu(title: "CursorLume")

        let enableItem = NSMenuItem(
            title: "Enable CursorLume",
            action: #selector(toggleCursorLume),
            keyEquivalent: "e"
        )
        enableItem.target = self
        menu.addItem(enableItem)

        let disableItem = NSMenuItem(
            title: "Disable CursorLume",
            action: #selector(toggleCursorLume),
            keyEquivalent: "d"
        )
        disableItem.target = self
        menu.addItem(disableItem)

        menu.addItem(NSMenuItem.separator())

        let themeMenu = NSMenu(title: "Choose Cursor Theme")
        for theme in themeStore.builtInThemes {
            let item = NSMenuItem(
                title: theme.name,
                action: #selector(selectTheme(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = theme.id
            item.state = theme.id == themeStore.currentTheme.id ? .on : .off
            themeMenu.addItem(item)
        }
        let themeItem = NSMenuItem(title: "Choose Cursor Theme", action: nil, keyEquivalent: "")
        themeItem.submenu = themeMenu
        menu.addItem(themeItem)

        let sizeMenu = NSMenu(title: "Cursor Size")
        let sizes: [Double] = [16, 24, 32, 48, 64]
        for size in sizes {
            let item = NSMenuItem(
                title: "\(Int(size)) px",
                action: #selector(selectSize(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = size
            item.state = abs(size - themeStore.currentTheme.size) < 0.5 ? .on : .off
            sizeMenu.addItem(item)
        }
        let sizeItem = NSMenuItem(title: "Cursor Size", action: nil, keyEquivalent: "")
        sizeItem.submenu = sizeMenu
        menu.addItem(sizeItem)

        let clickEffectsItem = NSMenuItem(
            title: "Click Effects",
            action: #selector(toggleClickEffects),
            keyEquivalent: ""
        )
        clickEffectsItem.target = self
        menu.addItem(clickEffectsItem)

        menu.addItem(NSMenuItem.separator())

        let settingsItem = NSMenuItem(
            title: "Open Settings",
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        let emergencyItem = NSMenuItem(
            title: "Emergency Restore Cursor",
            action: #selector(emergencyRestore),
            keyEquivalent: "r"
        )
        emergencyItem.target = self
        menu.addItem(emergencyItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(
            title: "Quit",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        return menu
    }

    private func refreshMenu() {
        guard let menu = statusItem?.menu else { return }

        if let enableItem = menu.item(at: 0) {
            enableItem.isHidden = controller.isEnabled
        }
        if let disableItem = menu.item(at: 1) {
            disableItem.isHidden = !controller.isEnabled
        }

        if let themeMenu = menu.item(withTitle: "Choose Cursor Theme")?.submenu {
            for item in themeMenu.items {
                guard let id = item.representedObject as? String else { continue }
                item.state = id == themeStore.currentTheme.id ? .on : .off
            }
        }

        if let sizeMenu = menu.item(withTitle: "Cursor Size")?.submenu {
            for item in sizeMenu.items {
                guard let size = item.representedObject as? Double else { continue }
                item.state = abs(size - themeStore.currentTheme.size) < 0.5 ? .on : .off
            }
        }

        if let clickEffectsItem = menu.item(withTitle: "Click Effects") {
            clickEffectsItem.state = settings.showClickEffects ? .on : .off
        }
    }

    // MARK: - Actions

    @objc private func toggleCursorLume() {
        controller.toggle()
    }

    @objc private func selectTheme(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        themeStore.selectTheme(id: id)
    }

    @objc private func selectSize(_ sender: NSMenuItem) {
        guard let size = sender.representedObject as? Double else { return }
        themeStore.updateSize(size)
    }

    @objc private func toggleClickEffects() {
        controller.updateClickEffectsSetting(!settings.showClickEffects)
        refreshMenu()
    }

    @objc private func openSettings() {
        NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
        NSApp.activate(ignoringOtherApps: true)
    }


    @objc private func emergencyRestore() {
        controller.emergencyRestore()
    }

    @objc private func quit() {
        controller.quit()
    }

    // MARK: - Icon

    private func createMenuIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)
        image.lockFocus()

        let path = NSBezierPath()
        path.move(to: NSPoint(x: 2, y: 2))
        path.line(to: NSPoint(x: 14, y: 10))
        path.line(to: NSPoint(x: 8, y: 10))
        path.line(to: NSPoint(x: 8, y: 16))
        path.line(to: NSPoint(x: 5, y: 12))
        path.line(to: NSPoint(x: 2, y: 14))
        path.close()

        NSColor.white.setFill()
        path.fill()
        NSColor.black.setStroke()
        path.stroke()

        image.unlockFocus()
        image.isTemplate = true
        return image
    }
}
