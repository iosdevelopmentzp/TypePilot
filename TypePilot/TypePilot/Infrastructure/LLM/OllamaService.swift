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
        print("🔍 OllamaService: Checking if Ollama is available at \(baseURL)")
        guard let url = URL(string: "\(baseURL)/api/tags") else {
            print("❌ OllamaService: Invalid URL: \(baseURL)/api/tags")
            return false
        }
        
        print("🌐 OllamaService: Testing connection to \(url.absoluteString)")
        
        do {
            let (data, response) = try await session.data(from: url)
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            print("✅ OllamaService: Response received - Status: \(statusCode), Data size: \(data.count) bytes")
            let isAvailable = statusCode == 200
            print("📊 OllamaService: isAvailable = \(isAvailable)")
            return isAvailable
        } catch {
            print("❌ OllamaService: Connection failed - \(error.localizedDescription)")
            print("🔧 OllamaService: Error details: \(error)")
            return false
        }
    }
    
    func transform(text: String, type: TransformationType) async throws -> String {
        print("🔄 OllamaService: Starting transformation - Type: \(type.rawValue)")
        print("📝 OllamaService: Input text length: \(text.count) characters")
        print("🌐 OllamaService: Target URL: \(baseURL)/api/generate")
        
        guard let url = URL(string: "\(baseURL)/api/generate") else {
            print("❌ OllamaService: Invalid URL")
            throw LLMServiceError.serviceUnavailable
        }
        
        print("✅ OllamaService: URL created successfully: \(url.absoluteString)")
        
        // Simpler, more direct prompt structure
        let fullPrompt = "\(type.prompt)\n\n\(text)"
        print("📋 OllamaService: Using model: \(model)")
        print("💬 OllamaService: Prompt length: \(fullPrompt.count) characters")
        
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
        
        print("🚀 OllamaService: Sending request to Ollama...")
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            print("📥 OllamaService: Response received - Status: \(statusCode), Size: \(data.count) bytes")
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                print("❌ OllamaService: Invalid HTTP response - Status: \(statusCode)")
                throw LLMServiceError.invalidResponse
            }
            
            print("🔍 OllamaService: Decoding response...")
            let ollamaResponse = try JSONDecoder().decode(OllamaResponse.self, from: data)
            
            print("✅ OllamaService: Response decoded - Length: \(ollamaResponse.response.count) chars")
            print("📄 OllamaService: Raw response: \(ollamaResponse.response)")
            
            let cleanedText = ollamaResponse.response
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            print("🎯 OllamaService: Cleaned text length: \(cleanedText.count)")
            
            guard !cleanedText.isEmpty else {
                print("❌ OllamaService: Empty response after cleaning")
                throw LLMServiceError.emptyResponse
            }
            
            print("✅ OllamaService: Transformation completed successfully")
            return cleanedText
        } catch let error as LLMServiceError {
            print("❌ OllamaService: LLM error - \(error.localizedDescription)")
            throw error
        } catch {
            print("❌ OllamaService: Network error - \(error.localizedDescription)")
            print("🔧 OllamaService: Error details: \(error)")
            throw LLMServiceError.networkError(error)
        }
    }
}
