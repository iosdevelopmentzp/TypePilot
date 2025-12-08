//
//  DIContainer.swift
//  TypePilot
//
//  Dependency Injection Container
//

import Foundation

class DIContainer {
    static let shared = DIContainer()
    
    private init() {}
    
    lazy var llmService: ILLMService = {
        // Using real Ollama service with Llama 3.1 8B (high quality)
        OllamaService(model: "llama3.1:8b")
        
        // For testing without Ollama, use MockLLMService() instead
        // For faster but lower quality, use: OllamaService(model: "llama3.2:1b")
    }()
    
    lazy var textService: ITextService = {
        TextService()
    }()
    
    lazy var transformTextUseCase: ITransformTextUseCase = {
        TransformTextUseCase(
            textService: textService,
            llmService: llmService
        )
    }()
    
    lazy var appViewModel: AppViewModel = {
        AppViewModel(
            transformTextUseCase: transformTextUseCase,
            llmService: llmService,
            textService: textService
        )
    }()
}
