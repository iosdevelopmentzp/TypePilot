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
        // Switch to OllamaService() when Ollama is installed
        MockLLMService()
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
