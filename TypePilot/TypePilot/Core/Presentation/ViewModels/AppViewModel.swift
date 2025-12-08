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
    private let textService: ITextService
    
    // Cache selected text when menu bar is clicked
    private var cachedSelectedText: String?
    
    init(transformTextUseCase: ITransformTextUseCase, llmService: ILLMService, textService: ITextService) {
        self.transformTextUseCase = transformTextUseCase
        self.llmService = llmService
        self.textService = textService
    }
    
    func captureSelectedText() async {
        print("📸 AppViewModel: Capturing selected text before menu opens...")
        do {
            cachedSelectedText = try await textService.getSelectedText()
            print("✅ AppViewModel: Cached text length: \(cachedSelectedText?.count ?? 0)")
        } catch {
            print("⚠️  AppViewModel: Could not cache text: \(error)")
            cachedSelectedText = nil
        }
    }
    
    func getCachedText() -> String? {
        defer { cachedSelectedText = nil } // Clear after use
        return cachedSelectedText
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
            // Use cached text if available (from menu click)
            let textToTransform: String
            if let cached = cachedSelectedText {
                print("✅ AppViewModel: Using cached text from menu capture")
                textToTransform = cached
                cachedSelectedText = nil // Clear cache after use
            } else {
                print("⚠️  AppViewModel: No cached text, trying to get selection now...")
                textToTransform = try await textService.getSelectedText()
            }
            
            // Transform the text
            let transformedText = try await llmService.transform(text: textToTransform, type: type)
            
            // Replace or copy
            if shouldReplace {
                try await textService.replaceSelectedText(with: transformedText)
            } else {
                try textService.copyToClipboard(transformedText)
            }
            
            lastTransformation = TextTransformation(
                originalText: textToTransform,
                transformedText: transformedText,
                type: type,
                timestamp: Date()
            )
            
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
    
    func transformWithText(text: String, type: TransformationType) async {
        print("🔄 AppViewModel: transformWithText() called for \(type.rawValue)")
        guard !isProcessing else {
            print("⏸️  AppViewModel: Already processing, skipping")
            return
        }
        
        isProcessing = true
        lastError = nil
        statusMessage = "Processing..."
        print("⚙️  AppViewModel: Starting transformation with provided text...")
        
        do {
            // Transform the provided text (no need to get selection)
            let transformedText = try await llmService.transform(text: text, type: type)
            
            lastTransformation = TextTransformation(
                originalText: text,
                transformedText: transformedText,
                type: type,
                timestamp: Date()
            )
            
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
