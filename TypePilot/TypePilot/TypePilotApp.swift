//
//  TypePilotApp.swift
//  TypePilot
//
//  Created by Dmytro Vorko on 8/12/25.
//

import SwiftUI
import ApplicationServices

@main
struct TypePilotApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
        print("🚀 TypePilot: App init started")
    }
    
    var body: some Scene {
        // Main Window
        Window("TypePilot", id: "main") {
            TextTransformWindow(viewModel: AppContext.shared.getViewModel())
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        
        // Menu Bar Extra (for quick access)
        MenuBarExtra("TypePilot", systemImage: "text.bubble") {
            MenuBarView(viewModel: AppContext.shared.getViewModel())
        }
        .menuBarExtraStyle(.window)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🎯 TypePilot: applicationDidFinishLaunching called")
        
        // Check if already trusted
        let alreadyTrusted = AXIsProcessTrusted()
        print("📋 TypePilot: Already trusted = \(alreadyTrusted)")
        
        if !alreadyTrusted {
            // Request Accessibility permission with prompt
            print("🔐 TypePilot: Requesting Accessibility permission with prompt...")
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
            let trusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
            print("✅ TypePilot: Permission check result = \(trusted)")
            
            if !trusted {
                print("⚠️  TypePilot: NOT TRUSTED - Opening System Settings directly...")
                // Dialog didn't appear, open System Settings manually
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.openAccessibilitySettings()
                }
            }
        } else {
            print("✅ TypePilot: Already has permission")
        }
        
        print("🎬 TypePilot: Setting up AppContext...")
        AppContext.shared.setup()
        print("✨ TypePilot: Setup complete!")
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        print("👋 TypePilot: Application terminating")
    }
    
    private func openAccessibilitySettings() {
        print("🔓 TypePilot: Opening Accessibility settings...")
        
        // Try the direct URL scheme first
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
            print("📱 TypePilot: Opened System Settings")
            
            // Show alert to guide user
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.showPermissionAlert()
            }
        }
    }
    
    private func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = """
        TypePilot needs Accessibility permission to work.
        
        Steps:
        1. In System Settings → Privacy & Security → Accessibility
        2. Find "TypePilot" in the list
        3. Toggle it ON
        4. Restart TypePilot
        
        If you don't see TypePilot in the list:
        - Click the "+" button
        - Navigate to: Applications or DerivedData
        - Add TypePilot.app
        """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Open Settings Again")
        
        let response = alert.runModal()
        if response == .alertSecondButtonReturn {
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
    }
}
