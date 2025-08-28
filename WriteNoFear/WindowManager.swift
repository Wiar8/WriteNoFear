import SwiftUI
import AppKit

class WindowManager: ObservableObject {
    static let shared = WindowManager()

    private var settingsWindow: NSWindow?
    private var settingsDelegate: NSWindowDelegate?

    private init() {}

    func openSettingsWindow() {
        // Si ya está abierta, traerla al frente
        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        // Crear nueva ventana
        let settingsView = SettingsView()
        let hostingController = NSHostingController(rootView: settingsView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 600),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )

        window.contentViewController = hostingController
        window.title = "WriteNoFear Settings"
        window.center()
        window.isReleasedWhenClosed = false

        // Configurar delegate para saber cuándo se cierra
        let delegate = SettingsWindowDelegate()
        window.delegate = delegate
        self.settingsDelegate = delegate

        settingsWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func closeSettingsWindow() {
        settingsWindow?.close()
    }

    func settingsWindowWillClose() {
        settingsWindow = nil
        settingsDelegate = nil
    }
}

class SettingsWindowDelegate: NSObject, NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        WindowManager.shared.settingsWindowWillClose()
    }
}