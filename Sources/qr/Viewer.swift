import AppKit

@MainActor
func showQRCode(_ data: Data) throws {
    let app = NSApplication.shared
    guard let image = NSImage(data: data) else {
        throw CocoaError(.fileReadCorruptFile)
    }

    app.setActivationPolicy(.regular)
    let menu = NSMenu()
    let commands = NSMenu()
    commands.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
    commands.addItem(withTitle: "Quit qr", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    let item = NSMenuItem()
    menu.addItem(item)
    item.submenu = commands
    app.mainMenu = menu

    let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 512, height: 512),
        styleMask: [.titled, .closable, .miniaturizable, .resizable],
        backing: .buffered, defer: false
    )
    window.title = "QR Code"
    window.isReleasedWhenClosed = false
    window.backgroundColor = .white
    let imageView = NSImageView(image: image)
    imageView.imageScaling = .scaleProportionallyUpOrDown
    window.contentView = imageView
    window.center()
    window.makeKeyAndOrderFront(nil)
    app.activate(ignoringOtherApps: true)

    let delegate = ViewerDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}

private final class ViewerDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
