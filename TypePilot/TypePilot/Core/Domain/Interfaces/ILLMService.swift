//
//  ILLMService.swift
//  TypePilot
//
//  Domain Interface
//

import Foundation

protocol ILLMService {
    func transform(text: String, type: TransformationType) async throws -> String
    func isAvailable() async -> Bool
}

enum LLMServiceError: LocalizedError {
    case serviceUnavailable
    case invalidResponse
    case networkError(Error)
    case emptyResponse
    
    var errorDescription: String? {
        switch self {
        case .serviceUnavailable:
            return "LLM service is not available. Please ensure Ollama is running."
        case .invalidResponse:
            return "Received invalid response from LLM service."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .emptyResponse:
            return "LLM returned an empty response."
        }
    }
}
