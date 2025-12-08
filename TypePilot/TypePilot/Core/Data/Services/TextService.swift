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
        guard accessibilityManager.checkAccessibilityPermission() else {
            throw TextServiceError.accessibilityPermissionDenied
        }
        
        if let selectedText = accessibilityManager.getSelectedText(), !selectedText.isEmpty {
            return selectedText
        }
        
        let previousClipboard = pasteboard.string(forType: .string)
        
        accessibilityManager.simulateCopy()
        
        try await Task.sleep(nanoseconds: 200_000_000)
        
        guard let copiedText = pasteboard.string(forType: .string),
              !copiedText.isEmpty else {
            if let previous = previousClipboard {
                pasteboard.clearContents()
                pasteboard.setString(previous, forType: .string)
            }
            throw TextServiceError.noTextSelected
        }
        
        if copiedText != previousClipboard {
            return copiedText
        }
        
        throw TextServiceError.noTextSelected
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
