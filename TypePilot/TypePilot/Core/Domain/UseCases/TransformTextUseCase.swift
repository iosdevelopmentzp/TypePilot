//
//  TransformTextUseCase.swift
//  TypePilot
//
//  Domain Use Case
//

import Foundation

protocol ITransformTextUseCase {
    func execute(type: TransformationType, shouldReplace: Bool) async throws -> TextTransformation
}

class TransformTextUseCase: ITransformTextUseCase {
    private let textService: ITextService
    private let llmService: ILLMService
    
    init(textService: ITextService, llmService: ILLMService) {
        self.textService = textService
        self.llmService = llmService
    }
    
    func execute(type: TransformationType, shouldReplace: Bool = true) async throws -> TextTransformation {
        let selectedText = try await textService.getSelectedText()
        
        guard !selectedText.isEmpty else {
            throw TextServiceError.noTextSelected
        }
        
        let transformedText = try await llmService.transform(text: selectedText, type: type)
        
        if shouldReplace {
            try await textService.replaceSelectedText(with: transformedText)
        } else {
            try textService.copyToClipboard(transformedText)
        }
        
        return TextTransformation(
            originalText: selectedText,
            transformedText: transformedText,
            type: type,
            status: .completed
        )
    }
}
