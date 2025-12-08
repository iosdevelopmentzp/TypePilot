//
//  ITextService.swift
//  TypePilot
//
//  Domain Interface
//

import Foundation

protocol ITextService {
    func getSelectedText() async throws -> String
    func replaceSelectedText(with text: String) async throws
    func copyToClipboard(_ text: String) throws
    func getClipboardText() throws -> String?
}

enum TextServiceError: LocalizedError {
    case accessibilityPermissionDenied
    case noTextSelected
    case clipboardAccessFailed
    case pasteOperationFailed
    
    var errorDescription: String? {
        switch self {
        case .accessibilityPermissionDenied:
            return "Accessibility permission is required. Please enable it in System Settings."
        case .noTextSelected:
            return "No text is currently selected."
        case .clipboardAccessFailed:
            return "Failed to access clipboard."
        case .pasteOperationFailed:
            return "Failed to paste text."
        }
    }
}
