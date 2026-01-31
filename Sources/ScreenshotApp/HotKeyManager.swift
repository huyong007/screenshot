import Carbon

final class HotKeyManager {
  var onHotKey: (() -> Void)?

  private var hotKeyRef: EventHotKeyRef?
  private var handlerRef: EventHandlerRef?
  private var hotKeyID: EventHotKeyID

  init(keyCode: UInt32, modifiers: UInt32) {
    hotKeyID = EventHotKeyID(signature: HotKeyManager.signature, id: 1)

    let status = RegisterEventHotKey(
      keyCode,
      modifiers,
      hotKeyID,
      GetEventDispatcherTarget(),
      0,
      &hotKeyRef
    )

    if status == noErr {
      var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
      InstallEventHandler(
        GetEventDispatcherTarget(),
        { _, eventRef, userData in
          guard let eventRef = eventRef, let userData = userData else { return noErr }
          var hotKeyID = EventHotKeyID()
          let status = GetEventParameter(
            eventRef,
            UInt32(kEventParamDirectObject),
            UInt32(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
          )
          if status == noErr && hotKeyID.signature == HotKeyManager.signature {
            let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()
            manager.onHotKey?()
          }
          return noErr
        },
        1,
        &eventType,
        UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()),
        &handlerRef
      )
    }
  }

  deinit {
    if let hotKeyRef { UnregisterEventHotKey(hotKeyRef) }
    if let handlerRef { RemoveEventHandler(handlerRef) }
  }

  private static let signature = OSType(0x53484F54) // 'SHOT'
}

