# TypePilot - Quick Reference

## Project Structure

```
TypePilot/
├── TypePilotApp.swift          # App entry point, MenuBar setup
├── Info.plist                  # App configuration (LSUIElement, permissions)
│
├── Core/                       # Application core (Clean Architecture)
│   ├── Domain/                 # Business logic layer
│   │   ├── Entities/
│   │   │   └── TextTransformation.swift      # Domain model
│   │   ├── UseCases/
│   │   │   └── TransformTextUseCase.swift   # Business logic
│   │   └── Interfaces/
│   │       ├── ITextService.swift           # Text operations port
│   │       └── ILLMService.swift            # LLM operations port
│   │
│   ├── Data/                   # Data layer
│   │   └── Services/
│   │       └── TextService.swift            # ITextService implementation
│   │
│   └── Presentation/           # UI layer (MVVM)
│       ├── ViewModels/
│       │   └── AppViewModel.swift           # Main ViewModel
│       └── Views/
│           └── MenuBarView.swift            # Menu bar UI
│
├── Infrastructure/             # External integrations
│   ├── Accessibility/
│   │   └── AccessibilityManager.swift       # macOS Accessibility API
│   ├── Hotkey/
│   │   └── HotkeyManager.swift              # Global hotkey handling
│   └── LLM/
│       └── OllamaService.swift              # Ollama integration
│
└── Common/                     # Shared components
    ├── DIContainer.swift                    # Dependency injection
    └── AppContext.swift                     # App lifecycle & coordination
```

## Key Classes & Responsibilities

| Class | Layer | Responsibility |
|-------|-------|----------------|
| `TextTransformation` | Domain/Entities | Represents a text transformation operation |
| `TransformationType` | Domain/Entities | Enum of available transformations |
| `ITextService` | Domain/Interfaces | Interface for text operations |
| `ILLMService` | Domain/Interfaces | Interface for LLM operations |
| `TransformTextUseCase` | Domain/UseCases | Orchestrates text transformation flow |
| `TextService` | Data/Services | Implements text selection/replacement |
| `OllamaService` | Data/Services | Implements LLM communication |
| `AppViewModel` | Presentation/ViewModels | Manages UI state and coordinates actions |
| `MenuBarView` | Presentation/Views | Menu bar interface |
| `AccessibilityManager` | Infrastructure | Wraps macOS Accessibility API |
| `HotkeyManager` | Infrastructure | Manages global hotkeys |
| `DIContainer` | Common | Creates and manages dependencies |
| `AppContext` | Common | App initialization and lifecycle |

## Common Tasks

### Add New Transformation Type

1. **Domain Layer** - Add to `TextTransformation.swift`:
```swift
enum TransformationType: String, CaseIterable {
    // existing cases...
    case yourNew = "Your New Transformation"
    
    var prompt: String {
        switch self {
        // existing cases...
        case .yourNew:
            return "Your custom prompt:"
        }
    }
}
```

2. **App Context** - Register hotkey in `AppContext.swift`:
```swift
private func registerHotkeys() {
    // existing hotkeys...
    registerHotkey(
        key: UInt32(kVK_ANSI_Y),
        modifiers: UInt32(cmdKey | optionKey),
        transformationType: .yourNew
    )
}
```

3. **UI** - It's automatically added to menu (uses `allCases`)

### Change LLM Model

Edit `DIContainer.swift`:
```swift
lazy var llmService: ILLMService = {
    OllamaService(model: "llama3.2:3b")  // Change model here
}()
```

### Add New LLM Provider

1. Create new service implementing `ILLMService`
2. Update `DIContainer` to use new service
3. No changes needed in domain or presentation layers!

### Modify UI

Edit `MenuBarView.swift` - it's a standard SwiftUI view

### Debug Issues

Check these in order:
1. Accessibility permission granted?
2. Ollama running? (`ollama list`, `ollama serve`)
3. Check console logs in Xcode
4. Verify hotkeys in `AppContext`

## API Reference

### TransformTextUseCase
```swift
func execute(type: TransformationType, shouldReplace: Bool) async throws -> TextTransformation
```
- `type`: Which transformation to apply
- `shouldReplace`: If true, replaces selected text; if false, copies to clipboard

### ITextService
```swift
func getSelectedText() async throws -> String
func replaceSelectedText(with text: String) async throws
func copyToClipboard(_ text: String) throws
```

### ILLMService
```swift
func transform(text: String, type: TransformationType) async throws -> String
func isAvailable() async -> Bool
```

### AppViewModel (UI State)
```swift
@Published var isProcessing: Bool
@Published var statusMessage: String
@Published var lastError: String?
@Published var isOllamaAvailable: Bool
@Published var lastTransformation: TextTransformation?

func transform(type: TransformationType, shouldReplace: Bool) async
func checkOllamaStatus() async
```

## Hotkeys

| Hotkey | Transformation |
|--------|---------------|
| ⌘⌥R | Rephrase |
| ⌘⌥F | Make Formal |
| ⌘⌥G | Fix Grammar |

## Configuration Files

### Info.plist
- `LSUIElement = true` - Hides from Dock
- `NSAppleEventsUsageDescription` - Explains keyboard events usage
- `NSAccessibilityUsageDescription` - Explains accessibility usage

### DIContainer
- Central configuration point
- Change LLM provider, model, or URL here

## Testing Strategy

```
Domain Layer → Pure business logic, easiest to test
  ↓ Mock ITextService, ILLMService
  
Data Layer → Test service implementations
  ↓ Mock AccessibilityManager, URLSession
  
Presentation Layer → Test ViewModel
  ↓ Mock UseCases
  
Infrastructure → Integration tests with real APIs
```

## Troubleshooting Quick Fixes

| Issue | Solution |
|-------|----------|
| App in Dock | Check `LSUIElement` in Info.plist |
| No hotkeys | Grant Accessibility permission |
| Can't get text | Check Accessibility permission |
| Ollama error | Run `ollama serve` |
| Model not found | Run `ollama pull llama3.2:1b` |
| Build errors | Clean build folder (⇧⌘K) |

## Dependencies

- macOS 13.0+ (MenuBarExtra requirement)
- Ollama (running locally on port 11434)
- Xcode 14.0+
- No external Swift packages (pure macOS APIs)

## Performance Notes

- Text retrieval: ~200ms (includes clipboard simulation)
- LLM transformation: 1-5 seconds (depends on model and text length)
- Text replacement: ~300ms (includes clipboard restoration)
- Total typical operation: 2-6 seconds

## Future Enhancements

Potential areas for extension:
- [ ] Preferences window for model/URL configuration
- [ ] History of transformations
- [ ] Custom hotkey configuration UI
- [ ] Multiple LLM provider support (OpenAI, Anthropic)
- [ ] Translation feature
- [ ] Tone analysis before transformation
- [ ] Batch processing of multiple selections
