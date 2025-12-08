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
        
        // Simulate Cmd+C to copy selection
        print("⌨️  TextService: Simulating Cmd+C...")
        accessibilityManager.simulateCopy()
        
        // Wait for clipboard to update
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Read from clipboard
        guard let copiedText = pasteboard.string(forType: .string),
              !copiedText.isEmpty else {
            print("❌ TextService: Clipboard empty after copy")
            // Restore clipboard
            if let previous = previousClipboard {
                pasteboard.clearContents()
                pasteboard.setString(previous, forType: .string)
            }
            throw TextServiceError.noTextSelected
        }
        
        print("✅ TextService: Got text from clipboard, length: \(copiedText.count)")
        
        // Check if clipboard actually changed (new text was copied)
        if copiedText == previousClipboard {
            print("⚠️  TextService: Clipboard didn't change - no new selection")
            throw TextServiceError.noTextSelected
        }
        
        print("📄 TextService: Successfully retrieved selected text")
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
