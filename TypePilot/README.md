# TypePilot

A macOS menu bar application for real-time text transformation using local LLM (Ollama).

## Features

- 🎯 **Menu Bar Integration** - Always accessible from the macOS menu bar
- ⌨️ **Global Hotkeys** - Transform text without leaving your current application
- 🤖 **Local LLM** - Uses Ollama for privacy-focused text processing
- 🔄 **Multiple Transformations**:
  - Rephrase text (⌘⌥R)
  - Make formal (⌘⌥F)
  - Fix grammar (⌘⌥G)
  - Make casual
  - Make shorter
  - Make longer

## Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
TypePilot/
├── Core/
│   ├── Domain/              # Business logic & entities
│   │   ├── Entities/        # Domain models
│   │   ├── UseCases/        # Business use cases
│   │   └── Interfaces/      # Port definitions
│   ├── Data/                # Data layer implementations
│   │   ├── Services/        # Service implementations
│   │   └── Repositories/    # Data repositories
│   └── Presentation/        # UI layer
│       ├── ViewModels/      # MVVM ViewModels
│       └── Views/           # SwiftUI Views
├── Infrastructure/          # External integrations
│   ├── Accessibility/       # macOS Accessibility API
│   ├── Hotkey/             # Global hotkey management
│   └── LLM/                # Ollama integration
└── Common/                  # Shared utilities
    ├── DIContainer.swift    # Dependency injection
    └── AppContext.swift     # App lifecycle management
```

## Prerequisites

1. **macOS 13.0+** (for MenuBarExtra support)
2. **Xcode 14.0+**
3. **Ollama** installed and running locally

### Install Ollama

```bash
# Install Ollama
brew install ollama

# Start Ollama service
ollama serve

# Pull a lightweight model (in another terminal)
ollama pull llama3.2:1b
```

## Setup

1. Clone the repository
2. Open `TypePilot.xcodeproj` in Xcode
3. Build and run the project
4. Grant **Accessibility permissions** when prompted:
   - Go to System Settings → Privacy & Security → Accessibility
   - Add TypePilot and enable it

## Usage

### Via Menu Bar
1. Click the TypePilot icon in the menu bar
2. Select a transformation type
3. The app will process selected text in any application

### Via Hotkeys
1. Select text in any application
2. Press the hotkey:
   - **⌘⌥R** - Rephrase
   - **⌘⌥F** - Make Formal
   - **⌘⌥G** - Fix Grammar
3. Selected text will be automatically replaced

## Configuration

### Change Ollama Model

Edit `DIContainer.swift`:

```swift
lazy var llmService: ILLMService = {
    OllamaService(model: "your-model-name")
}()
```

### Change Ollama URL

Edit `DIContainer.swift`:

```swift
lazy var llmService: ILLMService = {
    OllamaService(baseURL: "http://your-url:port")
}()
```

### Add Custom Transformations

1. Add transformation type to `TransformationType` enum in `TextTransformation.swift`
2. Add prompt template
3. Register hotkey in `AppContext.swift`
4. Add UI button in `MenuBarView.swift`

## Development

### Running Tests

```bash
# Run unit tests
xcodebuild test -scheme TypePilot -destination 'platform=macOS'
```

### Key Components

- **AppContext**: Manages app lifecycle and hotkey registration
- **DIContainer**: Dependency injection container
- **TransformTextUseCase**: Core business logic for text transformation
- **OllamaService**: LLM service integration
- **TextService**: Handles text selection and replacement via Accessibility API
- **HotkeyManager**: Global hotkey registration and handling
- **AppViewModel**: MVVM ViewModel coordinating UI state

## Troubleshooting

### "Cannot connect to Ollama"
- Ensure Ollama is running: `ollama serve`
- Check if model is downloaded: `ollama list`
- Verify URL in configuration (default: http://localhost:11434)

### "Accessibility permission denied"
- Open System Settings → Privacy & Security → Accessibility
- Add TypePilot to the list and enable it
- Restart the application

### Hotkeys not working
- Check Accessibility permissions
- Ensure no conflicting hotkeys from other apps
- Try manually triggering from menu bar first

## License

MIT License

## Contributing

Contributions are welcome! Please follow clean architecture principles and maintain code quality.
