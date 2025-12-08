//
//  MockLLMService.swift
//  TypePilot
//
//  Mock LLM Service for testing without Ollama
//

import Foundation

class MockLLMService: ILLMService {
    func isAvailable() async -> Bool {
        return true
    }
    
    func transform(text: String, type: TransformationType) async throws -> String {
        try await Task.sleep(nanoseconds: 500_000_000)
        
        switch type {
        case .rephrase:
            return "REPHRASED: \(text)"
        case .formal:
            return "FORMAL: \(text)"
        case .casual:
            return "CASUAL: \(text)"
        case .shorter:
            return "SHORT: \(text)"
        case .longer:
            return "LONGER VERSION: \(text) with more details"
        case .fix:
            return "FIXED: \(text)"
        case .translateToEnglish:
            return "TRANSLATED TO EN: \(text)"
        case .translateToRussian:
            return "TRANSLATED TO RU: \(text)"
        }
    }
}
