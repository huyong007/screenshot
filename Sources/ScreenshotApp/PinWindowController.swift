import AppKit

final class PinWindowController: NSObject, NSWindowDelegate {
  private let window: NSWindow
  private let pinView: PinView
  var onClose: (() -> Void)?

  var currentTool: AnnotationTool {
    pinView.currentTool
  }

  init(image: NSImage) {
    pinView = PinView(image: image)

    let imageSize = image.size
    let contentRect = NSRect(origin: .zero, size: imageSize)
    window = NSWindow(
      contentRect: contentRect,
      styleMask: [.titled, .closable, .resizable],
      backing: .buffered,
      defer: false
    )

    window.title = "Pinned Capture"
    window.isMovableByWindowBackground = true
    window.level = .floating
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    window.contentView = pinView
    window.delegate = self
  }

  func show() {
    window.center()
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  func close() {
    window.close()
  }

  func setTool(_ tool: AnnotationTool) {
    pinView.currentTool = tool
  }

  func undo() {
    pinView.undoLastAnnotation()
  }

  func clearAnnotations() {
    pinView.clearAnnotations()
  }

  func copyAnnotatedImage() {
    pinView.copyAnnotatedImage()
  }

  func windowWillClose(_ notification: Notification) {
    onClose?()
  }
}
