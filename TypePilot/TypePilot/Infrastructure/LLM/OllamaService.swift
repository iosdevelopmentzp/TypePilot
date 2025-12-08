//
//  OllamaService.swift
//  TypePilot
//
//  Infrastructure - LLM
//

import Foundation

struct OllamaRequest: Codable {
    let model: String
    let prompt: String
    let stream: Bool
}

struct OllamaResponse: Codable {
    let model: String
    let response: String
    let done: Bool
    
    enum CodingKeys: String, CodingKey {
        case model
        case response
        case done
    }
}

class OllamaService: ILLMService {
    private let baseURL: String
    private let model: String
    private let session: URLSession
    
    init(
        baseURL: String = "http://localhost:11434",
        model: String = "llama3.2:1b",
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.model = model
        self.session = session
    }
    
    func isAvailable() async -> Bool {
        guard let url = URL(string: "\(baseURL)/api/tags") else {
            return false
        }
        
        do {
            let (_, response) = try await session.data(from: url)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }
    
    func transform(text: String, type: TransformationType) async throws -> String {
        guard let url = URL(string: "\(baseURL)/api/generate") else {
            throw LLMServiceError.serviceUnavailable
        }
        
        let fullPrompt = "\(type.prompt)\n\n\"\(text)\"\n\nProvide only the transformed text without any explanations or additional commentary:"
        
        let request = OllamaRequest(
            model: model,
            prompt: fullPrompt,
            stream: false
        )
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        urlRequest.timeoutInterval = 60
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw LLMServiceError.invalidResponse
            }
            
            let ollamaResponse = try JSONDecoder().decode(OllamaResponse.self, from: data)
            
            let cleanedText = ollamaResponse.response
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "^\"|\"$", with: "", options: .regularExpression)
            
            guard !cleanedText.isEmpty else {
                throw LLMServiceError.emptyResponse
            }
            
            return cleanedText
        } catch let error as LLMServiceError {
            throw error
        } catch {
            throw LLMServiceError.networkError(error)
        }
    }
}
