# TypePilot Architecture

## Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  MenuBarView (SwiftUI)                               │   │
│  │  - Displays menu bar interface                       │   │
│  │  - Handles user interactions                         │   │
│  └────────────────┬─────────────────────────────────────┘   │
│                   │ observes                                 │
│  ┌────────────────▼─────────────────────────────────────┐   │
│  │  AppViewModel (@MainActor, ObservableObject)         │   │
│  │  - UI state management                               │   │
│  │  - Coordinates use case execution                    │   │
│  │  - Handles errors and status updates                 │   │
│  └────────────────┬─────────────────────────────────────┘   │
└───────────────────┼──────────────────────────────────────────┘
                    │ calls
┌───────────────────▼──────────────────────────────────────────┐
│                      Domain Layer                            │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  TransformTextUseCase (Business Logic)               │   │
│  │  1. Get selected text                                │   │
│  │  2. Transform via LLM                                │   │
│  │  3. Replace/copy result                              │   │
│  └──────┬────────────────────────┬──────────────────────┘   │
│         │ depends on             │ depends on               │
│  ┌──────▼────────────┐    ┌──────▼────────────┐            │
│  │  ITextService     │    │  ILLMService      │            │
│  │  (Interface)      │    │  (Interface)      │            │
│  └──────┬────────────┘    └──────┬────────────┘            │
│         │                         │                          │
│  ┌──────▼─────────────────────────▼──────────────────────┐ │
│  │  Entities: TextTransformation, TransformationType    │ │
│  └──────────────────────────────────────────────────────┘ │
└───────────────────┬──────────────────┬───────────────────────┘
                    │ implemented by   │ implemented by
┌───────────────────▼──────────────────▼───────────────────────┐
│                      Data Layer                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  TextService (ITextService implementation)           │   │
│  │  - Manages text selection/replacement                │   │
│  │  - Clipboard operations                              │   │
│  │  - Uses AccessibilityManager                         │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  OllamaService (ILLMService implementation)          │   │
│  │  - HTTP communication with Ollama                    │   │
│  │  - Prompt construction                               │   │
│  │  - Response parsing                                  │   │
│  └──────────────────────────────────────────────────────┘   │
└───────────────────┬──────────────────┬───────────────────────┘
                    │ uses             │ uses
┌───────────────────▼──────────────────▼───────────────────────┐
│                  Infrastructure Layer                        │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  AccessibilityManager                                │   │
│  │  - AXUIElement API integration                       │   │
│  │  - Keyboard event simulation (Copy/Paste)            │   │
│  │  - Permission checking                               │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  HotkeyManager                                       │   │
│  │  - Global hotkey registration (Carbon API)           │   │
│  │  - Event handling                                    │   │
│  └──────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────┐
│                    Cross-Cutting Concerns                    │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  DIContainer (Dependency Injection)                  │   │
│  │  - Creates and manages dependencies                  │   │
│  │  - Singleton instances                               │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  AppContext (Application Lifecycle)                  │   │
│  │  - Hotkey registration                               │   │
│  │  - App initialization                                │   │
│  └──────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────┘
```

## Key Principles

### 1. Dependency Rule
- Dependencies point **inward** (toward domain)
- Domain layer has **no dependencies** on outer layers
- Outer layers depend on **interfaces** defined in domain

### 2. Separation of Concerns

**Domain Layer (Core Business Logic)**
- Contains business entities and rules
- Platform-independent
- No framework dependencies
- Defines interfaces (ports) for external services

**Data Layer**
- Implements domain interfaces
- Handles data persistence and retrieval
- Coordinates with infrastructure services

**Infrastructure Layer**
- Platform-specific implementations
- macOS API integrations
- External service integrations

**Presentation Layer**
- SwiftUI views and view models
- User interaction handling
- UI state management

### 3. MVVM Pattern

```
View (MenuBarView)
  ↓ user actions
ViewModel (AppViewModel)
  ↓ business requests
UseCases (TransformTextUseCase)
  ↓ data operations
Services (TextService, OllamaService)
```

## Data Flow Example

### User Presses Hotkey (⌘⌥R)

```
1. HotkeyManager (Infrastructure)
   → Captures global hotkey event
   
2. AppContext (Common)
   → Routes to AppViewModel
   
3. AppViewModel (Presentation)
   → Sets isProcessing = true
   → Updates statusMessage
   
4. TransformTextUseCase (Domain)
   → Executes business logic
   
5. TextService (Data) via ITextService
   → Gets selected text using AccessibilityManager
   
6. OllamaService (Data) via ILLMService
   → Transforms text using LLM
   
7. TextService (Data)
   → Replaces text using AccessibilityManager
   
8. AppViewModel (Presentation)
   → Updates UI state
   → Sets isProcessing = false
   
9. MenuBarView (Presentation)
   → Reflects updated state
```

## Benefits of This Architecture

✅ **Testability**: Each layer can be tested independently with mocks  
✅ **Maintainability**: Clear separation makes code easy to understand  
✅ **Scalability**: Easy to add new features without affecting existing code  
✅ **Flexibility**: Can swap implementations (e.g., different LLM provider)  
✅ **Reusability**: Domain logic is framework-independent  

## Extension Points

Want to add a new feature? Here's where to add code:

### New Transformation Type
1. Add enum case to `TransformationType` (Domain/Entities)
2. Add hotkey in `AppContext.registerHotkeys()` (Common)
3. Add UI button in `MenuBarView` (Presentation)

### Different LLM Provider
1. Create new service implementing `ILLMService` (Data/Services)
2. Update `DIContainer` to use new service (Common)

### New Text Source (not just selected text)
1. Add method to `ITextService` interface (Domain/Interfaces)
2. Implement in `TextService` (Data/Services)
3. Create new use case if needed (Domain/UseCases)

### Additional UI
1. Create new View in `Presentation/Views`
2. Add to `AppViewModel` if state management needed
3. Wire up in `TypePilotApp`
