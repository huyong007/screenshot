import AppKit

@main
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuItemValidation {
  private var window: NSWindow!
  private var overlayControllers: [OverlayWindowController] = []
  private var statusItem: NSStatusItem!
  private var hotKeyManager: HotKeyManager?
  private var lastCapturedImage: NSImage?
  private var pinController: PinWindowController?

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    NSApp.activate(ignoringOtherApps: true)

    let contentView = NSView(frame: NSRect(x: 0, y: 0, width: 360, height: 200))

    let button = NSButton(title: "Start Capture", target: self, action: #selector(startCapture))
    button.bezelStyle = .rounded
    button.frame = NSRect(x: 110, y: 80, width: 140, height: 32)
    contentView.addSubview(button)

    window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 360, height: 200),
      styleMask: [.titled, .closable, .miniaturizable],
      backing: .buffered,
      defer: false
    )
    window.center()
    window.title = "ScreenshotApp"
    window.contentView = contentView

    setupStatusBar()
    setupHotKey()
  }

  @objc private func startCapture() {
    window.orderOut(nil)
    overlayControllers = NSScreen.screens.map { screen in
      let controller = OverlayWindowController(screen: screen)
      controller.onSelection = { [weak self] rectInScreen in
        self?.captureAndCopy(rectInScreen: rectInScreen)
        self?.dismissOverlays()
        self?.window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
      }
      controller.onCancel = { [weak self] in
        self?.dismissOverlays()
        self?.window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
      }
      return controller
    }

    overlayControllers.forEach { $0.show() }
  }

  @objc private func showWindow() {
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  @objc private func quitApp() {
    NSApp.terminate(nil)
  }

  private func dismissOverlays() {
    overlayControllers.forEach { $0.close() }
    overlayControllers.removeAll()
  }

  private func captureAndCopy(rectInScreen: CGRect) {
    let imageRef = CGWindowListCreateImage(
      rectInScreen,
      .optionOnScreenOnly,
      kCGNullWindowID,
      [.bestResolution]
    )

    guard let cgImage = imageRef else { return }
    let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))

    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    pasteboard.writeObjects([nsImage])

    lastCapturedImage = nsImage
    showPin(for: nsImage)
  }

  private func setupStatusBar() {
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    if let button = statusItem.button {
      button.title = "Shot"
    }

    let menu = NSMenu()
    menu.addItem(NSMenuItem(title: "Start Capture", action: #selector(startCapture), keyEquivalent: "s"))
    menu.addItem(NSMenuItem(title: "Pin Last Capture", action: #selector(pinLastCapture), keyEquivalent: "p"))
    menu.addItem(NSMenuItem.separator())
    menu.addItem(NSMenuItem(title: "Tool: Arrow", action: #selector(selectArrowTool), keyEquivalent: "a"))
    menu.addItem(NSMenuItem(title: "Tool: Square", action: #selector(selectSquareTool), keyEquivalent: "r"))
    menu.addItem(NSMenuItem(title: "Copy Annotated Image", action: #selector(copyAnnotatedImage), keyEquivalent: "c"))
    menu.addItem(NSMenuItem(title: "Undo Annotation", action: #selector(undoAnnotation), keyEquivalent: "z"))
    menu.addItem(NSMenuItem(title: "Clear Annotations", action: #selector(clearAnnotations), keyEquivalent: ""))
    menu.addItem(NSMenuItem(title: "Show Window", action: #selector(showWindow), keyEquivalent: "w"))
    menu.addItem(NSMenuItem.separator())
    menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: ""))
    menu.items.forEach { $0.target = self }
    statusItem.menu = menu
  }

  private func setupHotKey() {
    hotKeyManager = HotKeyManager(
      keyCode: UInt32(kVK_ANSI_Q),
      modifiers: UInt32(cmdKey)
    )
    hotKeyManager?.onHotKey = { [weak self] in
      self?.startCapture()
    }
  }

  @objc private func pinLastCapture() {
    guard let image = lastCapturedImage else { return }
    showPin(for: image)
  }

  @objc private func selectArrowTool() {
    pinController?.setTool(.arrow)
  }

  @objc private func selectSquareTool() {
    pinController?.setTool(.rectangle)
  }

  @objc private func copyAnnotatedImage() {
    pinController?.copyAnnotatedImage()
  }

  @objc private func undoAnnotation() {
    pinController?.undo()
  }

  @objc private func clearAnnotations() {
    pinController?.clearAnnotations()
  }

  private func showPin(for image: NSImage) {
    pinController?.close()
    let controller = PinWindowController(image: image)
    controller.onClose = { [weak self] in
      if self?.pinController === controller {
        self?.pinController = nil
      }
    }
    pinController = controller
    controller.show()
  }

  func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
    switch menuItem.action {
    case #selector(pinLastCapture):
      return lastCapturedImage != nil
    case #selector(selectArrowTool), #selector(selectSquareTool):
      let hasPin = pinController != nil
      if let tool = pinController?.currentTool {
        if menuItem.action == #selector(selectArrowTool) {
          menuItem.state = (tool == .arrow) ? .on : .off
        } else if menuItem.action == #selector(selectSquareTool) {
          menuItem.state = (tool == .rectangle) ? .on : .off
        }
      } else {
        menuItem.state = .off
      }
      return hasPin
    case #selector(copyAnnotatedImage), #selector(undoAnnotation), #selector(clearAnnotations):
      return pinController != nil
    default:
      return true
    }
  }
}
