//
//  AppViewModel.swift
//  TypePilot
//
//  Presentation - ViewModel
//

import Foundation
import SwiftUI
internal import Combine

@MainActor
class AppViewModel: ObservableObject {
    @Published var isProcessing: Bool = false
    @Published var lastError: String?
    @Published var statusMessage: String = "Ready"
    @Published var lastTransformation: TextTransformation?
    @Published var isOllamaAvailable: Bool = false
    
    private let transformTextUseCase: ITransformTextUseCase
    private let llmService: ILLMService
    
    init(transformTextUseCase: ITransformTextUseCase, llmService: ILLMService) {
        self.transformTextUseCase = transformTextUseCase
        self.llmService = llmService
    }
    
    func checkOllamaStatus() async {
        isOllamaAvailable = await llmService.isAvailable()
        if isOllamaAvailable {
            statusMessage = "Ollama connected ✓"
        } else {
            statusMessage = "Ollama unavailable"
            lastError = "Cannot connect to Ollama. Please ensure it's running on localhost:11434"
        }
    }
    
    func transform(type: TransformationType, shouldReplace: Bool = true) async {
        print("🔄 AppViewModel: transform() called for \(type.rawValue)")
        guard !isProcessing else {
            print("⏸️  AppViewModel: Already processing, skipping")
            return
        }
        
        isProcessing = true
        lastError = nil
        statusMessage = "Processing..."
        print("⚙️  AppViewModel: Starting transformation...")
        
        do {
            let transformation = try await transformTextUseCase.execute(
                type: type,
                shouldReplace: shouldReplace
            )
            
            lastTransformation = transformation
            statusMessage = "Completed: \(type.rawValue)"
            print("✅ AppViewModel: Transformation completed successfully")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                if self?.statusMessage == "Completed: \(type.rawValue)" {
                    self?.statusMessage = "Ready"
                }
            }
        } catch {
            lastError = error.localizedDescription
            statusMessage = "Error"
            print("❌ AppViewModel: Transformation error: \(error)")
        }
        
        isProcessing = false
    }
}
