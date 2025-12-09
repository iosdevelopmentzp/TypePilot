# TypePilot

**AI-powered text transformation tool for macOS** - Rephrase, translate, and fix grammar in any app with a single click.

![TypePilot](https://img.shields.io/badge/Platform-macOS-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

- 🔄 **Rephrase** - Rewrite text in different ways
- 💼 **Make Formal** - Professional tone for business
- 😊 **Make Casual** - Friendly, conversational tone
- 📏 **Make Shorter** - Concise, to-the-point text
- 📈 **Make Longer** - Expand with more details
- ✅ **Fix Grammar** - Correct spelling and grammar mistakes
- 🌍 **Translate RU → EN** - Russian to English translation
- 🌍 **Translate EN → RU** - English to Russian translation

## 🎯 Use Cases

- **Slack/Teams messaging** - Quick rephrasing before sending
- **Email writing** - Make messages more formal or casual
- **Documentation** - Fix grammar and improve clarity
- **Content creation** - Expand or shorten text
- **Multilingual communication** - Translate between Russian and English

## 🚀 Quick Start

### Automatic Setup (Recommended)

```bash
git clone git@github.com:iosdevelopmentzp/TypePilot.git
cd TypePilot
./setup.sh
```

The script will:
1. Install Ollama (if not installed)
2. Start Ollama service
3. Download llama3.1:8b model (4.9 GB)
4. Verify everything is working

### Manual Setup

#### 1. Install Ollama

```bash
brew install ollama
```

#### 2. Start Ollama Service

```bash
brew services start ollama
```

#### 3. Download the Model

```bash
ollama pull llama3.1:8b
```

This downloads ~4.9 GB. Wait for completion.

#### 4. Verify Installation

```bash
# Check Ollama is running
curl http://localhost:11434/api/tags

# List installed models
ollama list
```

You should see:
```
llama3.1:8b    46e0c10c039e    4.9 GB
```

#### 5. Open in Xcode

```bash
cd TypePilot
open TypePilot.xcodeproj
```

Press **⌘R** to build and run.

## 🎨 How to Use

### Method 1: Menu Bar Dropdown (Recommended)

1. **Select text** anywhere (Slack, Notes, TextEdit, etc.)
2. **Click TypePilot icon** in menu bar (top right)
3. **Window appears** with your text pre-filled
4. **Choose transformation** (Rephrase, Formal, etc.)
5. **Copy result** or use as input for further refinement

### Method 2: Hotkeys (Coming Soon)

- `⌘⌥R` - Rephrase
- `⌘⌥F` - Make Formal
- `⌘⌥G` - Fix Grammar

## 🔧 Configuration

### System Requirements

- **macOS**: 13.0+ (Ventura or later)
- **RAM**: 8GB minimum, 16GB+ recommended
- **Storage**: 5GB for model

### Permissions Required

TypePilot needs **Accessibility** permission to:
- Read selected text from any application
- Replace text after transformation

**Grant permission:**
1. System Settings → Privacy & Security → Accessibility
2. Find TypePilot and toggle ON
3. Restart the app

### Switching Models

Edit `TypePilot/Common/DIContainer.swift` line 17:

**For better quality** (requires more RAM):
```swift
OllamaService(model: "llama3.1:13b")  // 7.3 GB
```

**For faster speed** (lower quality):
```swift
OllamaService(model: "llama3.2:1b")   // 1.3 GB
```

Then download the model:
```bash
ollama pull llama3.1:13b  # or llama3.2:1b
```

## 🏗️ Architecture

TypePilot follows **Clean Architecture** principles:

```
TypePilot/
├── Core/
│   ├── Domain/         # Entities, Use Cases (business logic)
│   ├── Data/           # Services, Repositories
│   └── Presentation/   # ViewModels, Views (MVVM)
├── Infrastructure/     # LLM, Hotkeys, Accessibility
└── Common/             # DI Container, App Context
```

### Key Design Patterns

- **MVVM** - Separation of UI and business logic
- **Dependency Injection** - Loose coupling, testable
- **Clean Architecture** - Domain-driven design
- **Protocol-Oriented** - Easy to swap implementations

## 🧪 Testing

### Test Cases

See `TEST_CASES.md` for comprehensive testing examples:
- Grammar mistakes from B1 speakers
- Casual ↔ Formal transformations
- Real-world scenarios (emails, Slack messages)

### Run Tests

```bash
# Test Ollama connection
curl http://localhost:11434/api/tags

# Test transformation
ollama run llama3.1:8b "Rephrase: Hello world"
```

## 🛠️ Development

### Project Structure

```
TypePilot2/
├── TypePilot/          # Xcode project
│   ├── TypePilot/      # Source code
│   ├── *.md            # Documentation
│   └── TypePilot.xcodeproj
├── setup.sh            # Setup script
└── README.md           # This file
```

### Adding New Transformations

1. **Add to enum** in `Core/Domain/Entities/TextTransformation.swift`:
```swift
case myTransform = "My Transform"
```

2. **Add prompt**:
```swift
case .myTransform:
    return "Task: Your prompt here..."
```

3. **Add icon** in `Core/Presentation/Views/TextTransformWindow.swift`:
```swift
case .myTransform:
    return "icon.name"
```

The UI automatically updates!

### Switching LLM Providers

Implement `ILLMService` protocol and update `DIContainer.swift`:

```swift
// Example: OpenAI
class OpenAIService: ILLMService {
    func transform(text: String, type: TransformationType) async throws -> String {
        // Your implementation
    }
}

// In DIContainer.swift
lazy var llmService: ILLMService = {
    OpenAIService()
}()
```

## 📚 Documentation

- **STATUS.md** - Current setup and configuration
- **ARCHITECTURE.md** - Design principles and diagrams
- **TEST_CASES.md** - Testing examples and scenarios
- **SETUP.md** - Detailed Xcode configuration
- **QUICK_REFERENCE.md** - API reference

## 🔍 Troubleshooting

### Ollama Not Running

```bash
# Restart service
brew services restart ollama

# Check status
brew services list | grep ollama

# Check port
lsof -i :11434
```

### Model Not Found

```bash
# Re-download model
ollama pull llama3.1:8b

# Verify
ollama list
```

### App Can't Access Text

1. Check Accessibility permission (System Settings)
2. Restart TypePilot
3. Try selecting text again

### Build Errors

```bash
# Clean build folder
cd TypePilot
xcodebuild clean
xcodebuild -project TypePilot.xcodeproj -scheme TypePilot build
```

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing`)
5. Open Pull Request

## 📄 License

MIT License - see LICENSE file for details

## 🙏 Acknowledgments

- **Ollama** - Local LLM runtime
- **Llama 3.1** - Meta's language model
- **SwiftUI** - Modern macOS UI framework

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/iosdevelopmentzp/TypePilot/issues)
- **Discussions**: [GitHub Discussions](https://github.com/iosdevelopmentzp/TypePilot/discussions)

---

**Made with ❤️ for daily productivity**

*Transform text, not your workflow.*
