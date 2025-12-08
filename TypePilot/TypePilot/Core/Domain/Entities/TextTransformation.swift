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
    case translateToEnglish = "RU → EN"
    case translateToRussian = "EN → RU"
    
    var prompt: String {
        switch self {
        case .rephrase:
            return "Task: Rephrase the text below in a different way. Keep the same meaning and tone. Do not answer questions, just rephrase.\n\nText to rephrase:"
        case .formal:
            return "Task: Rewrite the text below in a formal and professional tone. Do not answer or explain, just rewrite.\n\nText to rewrite:"
        case .casual:
            return "Task: Rewrite the text below in a casual and friendly tone. Do not answer or explain, just rewrite.\n\nText to rewrite:"
        case .shorter:
            return "Task: Make the text below shorter and more concise. Keep the same meaning.\n\nText to shorten:"
        case .longer:
            return "Task: Expand the text below with more details. Keep the same meaning and tone.\n\nText to expand:"
        case .fix:
            return "Task: Fix all grammar and spelling mistakes in the text below. Do not change the meaning or tone.\n\nText to fix:"
        case .translateToEnglish:
            return "Task: Translate the following Russian text to English. Provide only the English translation, nothing else.\n\nRussian text:"
        case .translateToRussian:
            return "Task: Translate the following English text to Russian. Provide only the Russian translation, nothing else.\n\nEnglish text:"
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
