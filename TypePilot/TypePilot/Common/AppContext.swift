//
//  AppContext.swift
//  TypePilot
//
//  Application Context - Manages app lifecycle and hotkeys
//

import Foundation
import Carbon

class AppContext {
    static let shared = AppContext()
    
    private let container: DIContainer
    private let hotkeyManager: HotkeyManager
    private var registeredHotkeys: [EventHotKeyID] = []
    
    private init() {
        self.container = DIContainer.shared
        self.hotkeyManager = HotkeyManager.shared
    }
    
    func setup() {
        print("🏗️  AppContext: setup() called")
        registerHotkeys()
        print("⌨️  AppContext: Hotkeys registered")
    }
    
    private func registerHotkeys() {
        print("🎹 AppContext: Registering hotkeys...")
        
        registerHotkey(
            key: UInt32(kVK_ANSI_R),
            modifiers: UInt32(cmdKey | optionKey),
            transformationType: .rephrase
        )
        
        registerHotkey(
            key: UInt32(kVK_ANSI_F),
            modifiers: UInt32(cmdKey | optionKey),
            transformationType: .formal
        )
        
        registerHotkey(
            key: UInt32(kVK_ANSI_G),
            modifiers: UInt32(cmdKey | optionKey),
            transformationType: .fix
        )
        
        print("✅ AppContext: \(registeredHotkeys.count) hotkeys registered")
    }
    
    private func registerHotkey(
        key: UInt32,
        modifiers: UInt32,
        transformationType: TransformationType
    ) {
        print("🔧 AppContext: Registering hotkey for \(transformationType.rawValue)...")
        if let hotkeyID = hotkeyManager.register(key: key, modifiers: modifiers) { [weak self] in
            guard let self = self else { return }
            print("🎯 AppContext: Hotkey triggered for \(transformationType.rawValue)")
            
            Task { @MainActor in
                await self.container.appViewModel.transform(type: transformationType)
            }
        } {
            registeredHotkeys.append(hotkeyID)
            print("✅ AppContext: Registered hotkey for \(transformationType.rawValue)")
        } else {
            print("❌ AppContext: Failed to register hotkey for \(transformationType.rawValue)")
        }
    }
    
    func getViewModel() -> AppViewModel {
        return container.appViewModel
    }
}
