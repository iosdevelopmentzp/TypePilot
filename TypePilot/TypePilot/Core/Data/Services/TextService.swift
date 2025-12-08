//
//  TextService.swift
//  TypePilot
//
//  Data Layer - Service Implementation
//

import Foundation
import AppKit

class TextService: ITextService {
    private let accessibilityManager: AccessibilityManager
    private let pasteboard: NSPasteboard
    
    init(
        accessibilityManager: AccessibilityManager = .shared,
        pasteboard: NSPasteboard = .general
    ) {
        self.accessibilityManager = accessibilityManager
        self.pasteboard = pasteboard
    }
    
    func getSelectedText() async throws -> String {
        print("📋 TextService: Getting selected text via clipboard method...")
        
        guard accessibilityManager.checkAccessibilityPermission() else {
            print("❌ TextService: No accessibility permission")
            throw TextServiceError.accessibilityPermissionDenied
        }
        
        // Save current clipboard
        let previousClipboard = pasteboard.string(forType: .string)
        print("💾 TextService: Saved clipboard, length: \(previousClipboard?.count ?? 0)")
        
        // Clear clipboard first to ensure we can detect new copy
        pasteboard.clearContents()
        
        // Simulate Cmd+C to copy selection
        print("⌨️  TextService: Simulating Cmd+C...")
        accessibilityManager.simulateCopy()
        
        // Wait for clipboard to update
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Read from clipboard
        guard let copiedText = pasteboard.string(forType: .string),
              !copiedText.isEmpty else {
            print("❌ TextService: Clipboard empty after copy - no text selected")
            // Restore clipboard
            if let previous = previousClipboard {
                pasteboard.clearContents()
                pasteboard.setString(previous, forType: .string)
                print("🔄 TextService: Restored previous clipboard")
            }
            throw TextServiceError.noTextSelected
        }
        
        print("✅ TextService: Got text from clipboard, length: \(copiedText.count)")
        print("📄 TextService: Successfully retrieved selected text")
        
        // Don't restore clipboard yet - we might need the text for replacement
        return copiedText
    }
    
    func replaceSelectedText(with text: String) async throws {
        guard accessibilityManager.checkAccessibilityPermission() else {
            throw TextServiceError.accessibilityPermissionDenied
        }
        
        let previousClipboard = pasteboard.string(forType: .string)
        
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        
        try await Task.sleep(nanoseconds: 100_000_000)
        
        accessibilityManager.simulatePaste()
        
        try await Task.sleep(nanoseconds: 300_000_000)
        
        if let previous = previousClipboard {
            pasteboard.clearContents()
            pasteboard.setString(previous, forType: .string)
        }
    }
    
    func copyToClipboard(_ text: String) throws {
        pasteboard.clearContents()
        guard pasteboard.setString(text, forType: .string) else {
            throw TextServiceError.clipboardAccessFailed
        }
    }
    
    func getClipboardText() throws -> String? {
        return pasteboard.string(forType: .string)
    }
}
