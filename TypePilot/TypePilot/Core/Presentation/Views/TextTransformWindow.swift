//
//  TextTransformWindow.swift
//  TypePilot
//
//  Presentation - Main Window View
//

import SwiftUI

struct TextTransformWindow: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var inputText: String = ""
    @State private var outputText: String = ""
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            headerSection
            
            Divider()
            
            // Input Section
            inputSection
            
            // Transform Buttons
            transformButtons
            
            // Output Section
            outputSection
            
            // Bottom Actions
            bottomActions
        }
        .padding(20)
        .frame(width: 600, height: 550)
        .onAppear {
            // Capture selected text when window opens
            Task {
                await viewModel.captureSelectedText()
                
                // Use cached text if available
                if let cached = viewModel.getCachedText() {
                    inputText = cached
                    print("📋 Pre-filled with selected text: \(cached.count) chars")
                } else {
                    // Fallback to clipboard
                    loadClipboardText()
                }
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            Image(systemName: "text.bubble")
                .font(.title2)
                .foregroundColor(.blue)
            
            Text("TypePilot")
                .font(.title2)
                .fontWeight(.bold)
            
            Spacer()
            
            // Status indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(viewModel.isOllamaAvailable ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                
                Text(viewModel.isOllamaAvailable ? "Ready" : "Ollama Offline")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Input Text")
                    .font(.headline)
                
                Spacer()
                
                Button(action: loadClipboardText) {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.on.clipboard")
                        Text("Paste from Clipboard")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderless)
                
                Button(action: clearInput) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                        Text("Clear")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderless)
            }
            
            TextEditor(text: $inputText)
                .font(.body)
                .frame(height: 120)
                .border(Color.gray.opacity(0.3), width: 1)
                .cornerRadius(4)
        }
    }
    
    private var transformButtons: some View {
        VStack(spacing: 12) {
            Text("Select Transformation")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(TransformationType.allCases, id: \.self) { type in
                    Button(action: {
                        transformText(type: type)
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: iconForType(type))
                                .font(.title3)
                            Text(type.rawValue)
                                .font(.caption)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isProcessing || !viewModel.isOllamaAvailable || inputText.isEmpty)
                }
            }
        }
    }
    
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Output")
                    .font(.headline)
                
                Spacer()
                
                if viewModel.isProcessing {
                    HStack(spacing: 6) {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("Processing...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if !outputText.isEmpty {
                    Button(action: copyOutput) {
                        HStack(spacing: 4) {
                            Image(systemName: "doc.on.doc")
                            Text("Copy")
                        }
                        .font(.caption)
                    }
                    .buttonStyle(.borderless)
                    
                    Button(action: moveOutputToInput) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.circle")
                            Text("Use as Input")
                        }
                        .font(.caption)
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            if let error = viewModel.lastError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(4)
            }
            
            TextEditor(text: .constant(outputText))
                .font(.body)
                .frame(height: 120)
                .border(Color.gray.opacity(0.3), width: 1)
                .cornerRadius(4)
                .opacity(outputText.isEmpty ? 0.5 : 1.0)
                .overlay(
                    Group {
                        if outputText.isEmpty && !viewModel.isProcessing {
                            Text("Transformed text will appear here")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                )
        }
    }
    
    private var bottomActions: some View {
        HStack {
            Button("Check Ollama") {
                Task {
                    await viewModel.checkOllamaStatus()
                }
            }
            .disabled(viewModel.isProcessing)
            
            Spacer()
            
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
    }
    
    // MARK: - Actions
    
    private func loadClipboardText() {
        if let clipboardString = NSPasteboard.general.string(forType: .string) {
            inputText = clipboardString
            print("📋 Loaded \(clipboardString.count) characters from clipboard")
        }
    }
    
    private func clearInput() {
        inputText = ""
        outputText = ""
    }
    
    private func transformText(type: TransformationType) {
        guard !inputText.isEmpty else { return }
        
        outputText = "" // Clear previous output
        
        Task {
            await viewModel.transformWithText(text: inputText, type: type)
            
            // Update output when transformation completes
            if let transformation = viewModel.lastTransformation,
               let transformed = transformation.transformedText {
                await MainActor.run {
                    outputText = transformed
                }
            }
        }
    }
    
    private func copyOutput() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(outputText, forType: .string)
        print("📋 Copied output to clipboard")
    }
    
    private func moveOutputToInput() {
        inputText = outputText
        outputText = ""
    }
    
    private func iconForType(_ type: TransformationType) -> String {
        switch type {
        case .rephrase:
            return "arrow.triangle.2.circlepath"
        case .formal:
            return "briefcase"
        case .casual:
            return "message"
        case .shorter:
            return "arrow.down.right.and.arrow.up.left"
        case .longer:
            return "arrow.up.left.and.arrow.down.right"
        case .fix:
            return "checkmark.circle"
        }
    }
}
