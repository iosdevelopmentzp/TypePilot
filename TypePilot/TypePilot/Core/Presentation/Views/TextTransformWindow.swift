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
        VStack(spacing: 12) {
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
        .padding(EdgeInsets(top: 8, leading: 16, bottom: 16, trailing: 16))
        .frame(width: 500, height: 600)
        .fixedSize()
        .background(Color(NSColor.windowBackgroundColor))
        .preferredColorScheme(.light)
        .onAppear {
            // Check Ollama status first
            Task {
                await viewModel.checkOllamaStatus()
            }
            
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
                .foregroundColor(.primary)
            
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
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Input Text")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: loadClipboardText) {
                    HStack(spacing: 3) {
                        Image(systemName: "doc.on.clipboard")
                        Text("Paste")
                    }
                    .font(.caption2)
                }
                .buttonStyle(.borderless)
                
                Button(action: clearInput) {
                    HStack(spacing: 3) {
                        Image(systemName: "trash")
                        Text("Clear")
                    }
                    .font(.caption2)
                }
                .buttonStyle(.borderless)
            }
            
            TextEditor(text: $inputText)
                .font(.system(size: 13))
                .frame(height: 100)
                .border(Color.gray.opacity(0.3), width: 1)
                .cornerRadius(4)
                .scrollContentBackground(.hidden)
                .background(Color.white)
        }
    }
    
    private var transformButtons: some View {
        VStack(spacing: 6) {
            Text("Transformations")
                .font(.caption2)
                .foregroundColor(.secondary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 6) {
                ForEach(TransformationType.allCases, id: \.self) { type in
                    Button(action: {
                        transformText(type: type)
                    }) {
                        VStack(spacing: 2) {
                            Image(systemName: iconForType(type))
                                .font(.system(size: 14))
                            Text(type.rawValue)
                                .font(.system(size: 10))
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(inputText.isEmpty || viewModel.isProcessing || !viewModel.isOllamaAvailable ? Color.gray.opacity(0.1) : Color.blue.opacity(0.08))
                        .cornerRadius(5)
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isProcessing || !viewModel.isOllamaAvailable || inputText.isEmpty)
                }
            }
        }
    }
    
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Output")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if viewModel.isProcessing {
                    HStack(spacing: 4) {
                        ProgressView()
                            .scaleEffect(0.6)
                        Text("Processing...")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                if !outputText.isEmpty {
                    Button(action: copyOutput) {
                        HStack(spacing: 3) {
                            Image(systemName: "doc.on.doc")
                            Text("Copy")
                        }
                        .font(.caption2)
                    }
                    .buttonStyle(.borderless)
                    
                    Button(action: moveOutputToInput) {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.up.circle")
                            Text("To Input")
                        }
                        .font(.caption2)
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            if let error = viewModel.lastError {
                Text(error)
                    .font(.caption2)
                    .foregroundColor(.red)
                    .padding(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(4)
            }
            
            ScrollView {
                Text(outputText.isEmpty ? "Transformed text will appear here" : outputText)
                    .font(.system(size: 13))
                    .foregroundColor(outputText.isEmpty ? .secondary : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .frame(height: 100)
            .background(Color.white)
            .border(Color.gray.opacity(0.3), width: 1)
            .cornerRadius(4)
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
        case .translateToEnglish:
            return "character.cursor.ibeam"
        case .translateToRussian:
            return "character.textbox"
        }
    }
}
