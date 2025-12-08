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
        // Using real Ollama service
        OllamaService()
        
        // For testing without Ollama, use MockLLMService() instead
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
            llmService: llmService
        )
    }()
}
