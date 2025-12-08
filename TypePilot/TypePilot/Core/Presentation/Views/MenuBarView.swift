//
//  MenuBarView.swift
//  TypePilot
//
//  Presentation - View
//

import SwiftUI

struct MenuBarView: View {
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            statusSection
            Divider()
            transformationButtons
            Divider()
            settingsSection
            Divider()
            quitButton
        }
        .padding(8)
        .frame(width: 280)
        .task {
            await viewModel.checkOllamaStatus()
        }
        .onAppear {
            // Capture selected text when menu opens
            Task {
                await viewModel.captureSelectedText()
            }
        }
    }
    
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: viewModel.isProcessing ? "gearshape.fill" : "checkmark.circle.fill")
                    .foregroundColor(viewModel.isProcessing ? .orange : (viewModel.isOllamaAvailable ? .green : .red))
                    .imageScale(.small)
                
                Text(viewModel.statusMessage)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if viewModel.isProcessing {
                    ProgressView()
                        .scaleEffect(0.6)
                }
            }
            
            if let error = viewModel.lastError {
                Text(error)
                    .font(.caption2)
                    .foregroundColor(.red)
                    .lineLimit(2)
            }
        }
    }
    
    private var transformationButtons: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Transform Text")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ForEach(TransformationType.allCases, id: \.self) { type in
                Button(action: {
                    Task {
                        await viewModel.transform(type: type)
                    }
                }) {
                    HStack {
                        Text(type.rawValue)
                        Spacer()
                        Text(shortcutForType(type))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .disabled(viewModel.isProcessing || !viewModel.isOllamaAvailable)
            }
        }
    }
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button("Check Ollama Status") {
                Task {
                    await viewModel.checkOllamaStatus()
                }
            }
            .disabled(viewModel.isProcessing)
            
            Button("Open Accessibility Settings") {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                    NSWorkspace.shared.open(url)
                }
            }
        }
    }
    
    private var quitButton: some View {
        Button("Quit TypePilot") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: .command)
    }
    
    private func shortcutForType(_ type: TransformationType) -> String {
        switch type {
        case .rephrase:
            return "⌘⌥R"
        case .formal:
            return "⌘⌥F"
        case .fix:
            return "⌘⌥G"
        default:
            return ""
        }
    }
}
