# 🚀 TypePilot - Implementation Checklist

Use this checklist to set up and verify your TypePilot installation.

## ✅ Phase 1: Prerequisites (Before Opening Xcode)

### Install Ollama
- [ ] Install Ollama: `brew install ollama`
- [ ] Verify installation: `ollama --version`
- [ ] Start Ollama service: `ollama serve` (keep terminal open)
- [ ] Open new terminal for next steps

### Download LLM Model
- [ ] Pull model: `ollama pull llama3.2:1b`
- [ ] Verify model: `ollama list` (should show llama3.2:1b)
- [ ] Test model: `ollama run llama3.2:1b "hello"` (should respond)
- [ ] Exit test: Press `Ctrl+D`

### Verify Ollama API
- [ ] Test API: `curl http://localhost:11434/api/tags`
- [ ] Should return JSON with models list
- [ ] Keep `ollama serve` running in background

**Prerequisites Complete! ✓**

---

## ✅ Phase 2: Xcode Project Setup

### Open and Configure Project
- [ ] Open Xcode
- [ ] Open `TypePilot.xcodeproj`
- [ ] Wait for indexing to complete (watch progress bar)
- [ ] Select **TypePilot** target in Project Navigator

### Add Files to Build Target

**Method 1: Bulk Selection** (Recommended)
- [ ] Hold `Cmd` and click these folders in Project Navigator:
  - [ ] `Core` folder
  - [ ] `Infrastructure` folder  
  - [ ] `Common` folder
- [ ] Open **File Inspector** (right sidebar, ⌥⌘1)
- [ ] Under **Target Membership**, check **TypePilot**

**Method 2: Individual Files** (If bulk doesn't work)
- [ ] Expand `Core/Domain/Entities/`
  - [ ] Select `TextTransformation.swift` → Check **TypePilot** in File Inspector
- [ ] Expand `Core/Domain/Interfaces/`
  - [ ] Select `ITextService.swift` → Check **TypePilot**
  - [ ] Select `ILLMService.swift` → Check **TypePilot**
- [ ] Expand `Core/Domain/UseCases/`
  - [ ] Select `TransformTextUseCase.swift` → Check **TypePilot**
- [ ] Expand `Core/Data/Services/`
  - [ ] Select `TextService.swift` → Check **TypePilot**
- [ ] Expand `Core/Presentation/ViewModels/`
  - [ ] Select `AppViewModel.swift` → Check **TypePilot**
- [ ] Expand `Core/Presentation/Views/`
  - [ ] Select `MenuBarView.swift` → Check **TypePilot**
- [ ] Expand `Infrastructure/Accessibility/`
  - [ ] Select `AccessibilityManager.swift` → Check **TypePilot**
- [ ] Expand `Infrastructure/Hotkey/`
  - [ ] Select `HotkeyManager.swift` → Check **TypePilot**
- [ ] Expand `Infrastructure/LLM/`
  - [ ] Select `OllamaService.swift` → Check **TypePilot**
- [ ] Expand `Common/`
  - [ ] Select `DIContainer.swift` → Check **TypePilot**
  - [ ] Select `AppContext.swift` → Check **TypePilot**

### Configure Info.plist
- [ ] Select **TypePilot** target (top of navigator)
- [ ] Go to **Build Settings** tab
- [ ] Search for: `info.plist`
- [ ] Find **Packaging** section
- [ ] Set **Info.plist File** to: `TypePilot/Info.plist`
- [ ] Press Enter to confirm

### Set Deployment Target
- [ ] Select **TypePilot** target
- [ ] Go to **General** tab
- [ ] Under **Deployment Info**, find **Minimum Deployments**
- [ ] Set to: **macOS 13.0** or higher
- [ ] Confirm change

### Configure Sandbox (Development)
- [ ] Select **TypePilot** target
- [ ] Go to **Signing & Capabilities** tab
- [ ] If **App Sandbox** exists:
  - [ ] Click the **"-"** button next to "App Sandbox"
  - [ ] Confirm removal
- [ ] If no App Sandbox, skip this step

### Setup Code Signing
- [ ] Still in **Signing & Capabilities** tab
- [ ] Check **Automatically manage signing**
- [ ] Select your **Team** from dropdown
- [ ] Wait for provisioning to complete

### Remove Old ContentView (Optional)
- [ ] Select `ContentView.swift` in Project Navigator
- [ ] Press Delete key
- [ ] Choose **Move to Trash**
- [ ] If asked about targets, confirm

**Project Configuration Complete! ✓**

---

## ✅ Phase 3: Build and Run

### Clean Build
- [ ] Menu: **Product → Clean Build Folder** (or press `⇧⌘K`)
- [ ] Wait for cleaning to complete

### Build Project
- [ ] Menu: **Product → Build** (or press `⌘B`)
- [ ] Watch for build progress in toolbar
- [ ] Verify: **Build Succeeded** message appears
- [ ] If build fails, see Troubleshooting section below

### Run Application
- [ ] Click **Run** button (▶️) or press `⌘R`
- [ ] App will launch
- [ ] **Important**: No window will appear! This is correct!

### Verify Menu Bar Icon
- [ ] Look at top-right of screen (menu bar)
- [ ] Find **text bubble icon** (📱 style icon)
- [ ] If you see it: Success! ✓
- [ ] If you don't see it: Check Xcode console for errors

**App Is Running! ✓**

---

## ✅ Phase 4: Grant Permissions

### Accessibility Permission Dialog
- [ ] macOS shows dialog: "TypePilot would like to control this computer..."
- [ ] Click **"Open System Settings"** button
- [ ] System Settings opens to Privacy & Security

### Enable in System Settings
- [ ] Navigate to: **Privacy & Security → Accessibility**
- [ ] Find **TypePilot** in the list
- [ ] Toggle switch to **ON** (blue)
- [ ] Close System Settings

### Restart Application
- [ ] Return to Xcode
- [ ] Click **Stop** button (⏹) or press `⌘.`
- [ ] Click **Run** button (▶️) again or press `⌘R`
- [ ] App restarts with permissions

**Permissions Granted! ✓**

---

## ✅ Phase 5: Verify Functionality

### Check Status
- [ ] Click TypePilot icon in menu bar
- [ ] Menu opens showing options
- [ ] Top shows status indicator
- [ ] Verify: **"Ollama connected ✓"** with green circle
- [ ] If red circle, ensure `ollama serve` is still running

### Test via Menu Bar
- [ ] Open TextEdit or Notes app
- [ ] Type some text: `this is a simple test`
- [ ] Select the text (drag to highlight)
- [ ] Click TypePilot menu bar icon
- [ ] Click **"Rephrase"** button
- [ ] Wait 2-5 seconds
- [ ] Verify: Text is replaced with rephrased version
- [ ] **Success!** ✓

### Test Hotkeys
- [ ] In TextEdit, type: `lets test hotkey`
- [ ] Select the text
- [ ] Press: `⌘⌥R` (Command + Option + R)
- [ ] Wait 2-5 seconds
- [ ] Verify: Text is replaced
- [ ] **Hotkey works!** ✓

### Test Other Transformations
- [ ] Try **Make Formal** (⌘⌥F):
  - [ ] Type: `hey whats up`
  - [ ] Select text
  - [ ] Press `⌘⌥F`
  - [ ] Verify: Becomes more formal
- [ ] Try **Fix Grammar** (⌘⌥G):
  - [ ] Type: `i goes to store yesterday`
  - [ ] Select text
  - [ ] Press `⌘⌥G`
  - [ ] Verify: Grammar is corrected

### Test in Different Apps
- [ ] Try in Slack (if installed)
- [ ] Try in Messages app
- [ ] Try in Mail app
- [ ] Try in any text input field

**Full Functionality Verified! ✓**

---

## ✅ Phase 6: Final Checks

### Performance Check
- [ ] Transformation completes in 2-6 seconds
- [ ] No lag in UI
- [ ] Status updates properly
- [ ] No error messages

### Error Handling
- [ ] Click menu with no text selected
- [ ] Should show "No text is currently selected" error
- [ ] Stop `ollama serve` in terminal
- [ ] Click "Check Ollama Status"
- [ ] Should show "Ollama unavailable"
- [ ] Restart `ollama serve`
- [ ] Status returns to green ✓

### Menu Bar Behavior
- [ ] App does NOT appear in Dock
- [ ] App does NOT appear in Cmd+Tab
- [ ] Only icon in menu bar
- [ ] Clicking icon opens menu
- [ ] Clicking elsewhere closes menu

**All Tests Passed! ✓**

---

## 🎉 SUCCESS CRITERIA

You've successfully set up TypePilot when:

- ✅ Ollama is running and model is downloaded
- ✅ Project builds without errors in Xcode
- ✅ App icon appears in menu bar (text bubble)
- ✅ Accessibility permission is granted
- ✅ Status shows "Ollama connected ✓"
- ✅ Can rephrase text via menu bar
- ✅ Hotkeys work (⌘⌥R, ⌘⌥F, ⌘⌥G)
- ✅ Text is replaced in various apps
- ✅ App doesn't appear in Dock
- ✅ No console errors

**🎊 CONGRATULATIONS! TypePilot is fully operational!**

---

## 🐛 Troubleshooting

### Build Errors

**"Cannot find 'TextTransformation' in scope"**
- ↩️ Go back to Phase 2 → Add Files to Build Target
- ↩️ Verify all Swift files have **TypePilot** checked

**"Missing Info.plist"**
- ↩️ Go back to Phase 2 → Configure Info.plist
- ↩️ Verify path is set correctly

**"MenuBarExtra is only available in macOS 13.0+"**
- ↩️ Go back to Phase 2 → Set Deployment Target
- ↩️ Set to macOS 13.0 or higher

### Runtime Issues

**Icon Not in Menu Bar**
- 🔍 Check Xcode console for crash errors
- 🔍 Verify LSUIElement in Info.plist is `true`
- 🔍 Try rebuilding: Clean Build Folder → Build

**"Ollama unavailable"**
- 🔍 Check terminal: Is `ollama serve` still running?
- 🔍 Test: `curl http://localhost:11434/api/tags`
- 🔍 Restart: Stop and restart `ollama serve`

**Hotkeys Don't Work**
- 🔍 Verify Accessibility permission is ON
- 🔍 Restart app after granting permission
- 🔍 Try menu bar option first to test basic function
- 🔍 Check for conflicting hotkeys in other apps

**"No text selected" Error**
- 🔍 Ensure text is visibly selected (highlighted)
- 🔍 Try in TextEdit first (most compatible)
- 🔍 Some apps (Terminal) need extra permissions

---

## 📞 Getting More Help

If issues persist:

1. Check **Xcode Console** for detailed errors
2. Review **FIRST_TIME_SETUP.md** for detailed steps
3. Read **TROUBLESHOOTING** section in README.md
4. Verify Ollama: `ollama list` and `ollama serve`
5. Check permissions: System Settings → Privacy & Security

---

## 🎯 Next Steps After Setup

Now that TypePilot is working:

- 📖 Read **QUICK_REFERENCE.md** for common tasks
- 🏗️ Read **ARCHITECTURE.md** to understand the code
- ⚙️ Customize transformations in `TextTransformation.swift`
- 🎨 Modify UI in `MenuBarView.swift`
- 🔧 Try different models: Edit `DIContainer.swift`
- 🚀 Build new features using the clean architecture!

**Enjoy using TypePilot! 🎉**
