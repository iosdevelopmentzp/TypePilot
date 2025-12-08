//
//  TextTransformation.swift
//  TypePilot
//
//  Domain Entity
//

import Foundation

enum TransformationType: String, CaseIterable {
    case rephrase = "Rephrase"
    case formal = "Make Formal"
    case casual = "Make Casual"
    case shorter = "Make Shorter"
    case longer = "Make Longer"
    case fix = "Fix Grammar"
    
    var prompt: String {
        switch self {
        case .rephrase:
            return "Rephrase the following text while keeping the same meaning:"
        case .formal:
            return "Rewrite the following text in a more formal and professional tone:"
        case .casual:
            return "Rewrite the following text in a more casual and friendly tone:"
        case .shorter:
            return "Make the following text shorter and more concise:"
        case .longer:
            return "Expand the following text with more details:"
        case .fix:
            return "Fix grammar and spelling in the following text:"
        }
    }
}

struct TextTransformation {
    let id: UUID
    let originalText: String
    let transformedText: String?
    let type: TransformationType
    let timestamp: Date
    let status: TransformationStatus
    let error: String?
    
    enum TransformationStatus {
        case pending
        case processing
        case completed
        case failed
    }
    
    init(
        id: UUID = UUID(),
        originalText: String,
        transformedText: String? = nil,
        type: TransformationType,
        timestamp: Date = Date(),
        status: TransformationStatus = .pending,
        error: String? = nil
    ) {
        self.id = id
        self.originalText = originalText
        self.transformedText = transformedText
        self.type = type
        self.timestamp = timestamp
        self.status = status
        self.error = error
    }
}
