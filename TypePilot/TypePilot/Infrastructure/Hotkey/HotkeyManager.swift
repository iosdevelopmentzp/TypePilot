//
//  HotkeyManager.swift
//  TypePilot
//
//  Infrastructure - Hotkey
//

import Carbon
import AppKit

extension EventHotKeyID: Hashable {
    public static func == (lhs: EventHotKeyID, rhs: EventHotKeyID) -> Bool {
        return lhs.signature == rhs.signature && lhs.id == rhs.id
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(signature)
        hasher.combine(id)
    }
}

class HotkeyManager {
    static let shared = HotkeyManager()
    
    private var eventHandler: EventHandlerRef?
    private var hotkeys: [EventHotKeyID: () -> Void] = [:]
    private var nextHotkeyID: UInt32 = 1
    
    private init() {}
    
    func register(
        key: UInt32,
        modifiers: UInt32,
        handler: @escaping () -> Void
    ) -> EventHotKeyID? {
        let hotkeyID = EventHotKeyID(
            signature: OSType(0x54505054),
            id: nextHotkeyID
        )
        nextHotkeyID += 1
        
        var hotKeyRef: EventHotKeyRef?
        let status = RegisterEventHotKey(
            key,
            modifiers,
            hotkeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        
        guard status == noErr else {
            print("Failed to register hotkey: \(status)")
            return nil
        }
        
        hotkeys[hotkeyID] = handler
        
        if eventHandler == nil {
            installEventHandler()
        }
        
        return hotkeyID
    }
    
    private func installEventHandler() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        
        InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, event, userData) -> OSStatus in
                guard let userData = userData else { return OSStatus(eventNotHandledErr) }
                let manager = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
                return manager.handleHotKeyEvent(event!)
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )
    }
    
    private func handleHotKeyEvent(_ event: EventRef) -> OSStatus {
        var hotkeyID = EventHotKeyID()
        let error = GetEventParameter(
            event,
            UInt32(kEventParamDirectObject),
            UInt32(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotkeyID
        )
        
        guard error == noErr else {
            return OSStatus(eventNotHandledErr)
        }
        
        if let handler = hotkeys[hotkeyID] {
            DispatchQueue.main.async {
                handler()
            }
            return noErr
        }
        
        return OSStatus(eventNotHandledErr)
    }
}
