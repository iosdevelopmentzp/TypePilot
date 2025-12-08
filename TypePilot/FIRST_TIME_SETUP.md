# TypePilot - First Time Setup Guide

This guide will help you get TypePilot running for the first time.

## Prerequisites Setup

### 1. Install Ollama

```bash
# Install using Homebrew
brew install ollama

# Verify installation
ollama --version
```

### 2. Download LLM Model

```bash
# In a terminal window, start Ollama service
ollama serve

# In another terminal, pull a lightweight model
ollama pull llama3.2:1b

# Verify model is downloaded
ollama list
```

Expected output:
```
NAME              ID              SIZE      MODIFIED
llama3.2:1b       abc123def       1.3 GB    2 minutes ago
```

### 3. Test Ollama

```bash
# Test the model works
ollama run llama3.2:1b "Hello, how are you?"
```

If you get a response, Ollama is working correctly! Press `Ctrl+D` to exit.

## Xcode Project Setup

### Step 1: Open Project

1. Navigate to the project folder
2. Open `TypePilot.xcodeproj` in Xcode
3. Wait for Xcode to index the project

### Step 2: Add All Files to Target

In Xcode, you need to manually add the new files to the build target:

1. In **Project Navigator** (left sidebar), hold `Cmd` and click these folders:
   - `Core`
   - `Infrastructure`
   - `Common`
   - `Info.plist`

2. With files selected, open **File Inspector** (right sidebar)
3. Under **Target Membership**, ensure **TypePilot** is checked

Alternatively, add files one by one:
- Open each folder in Project Navigator
- Select each `.swift` file
- Check **TypePilot** in Target Membership (File Inspector)

### Step 3: Configure Info.plist

1. Select **TypePilot** target (top of Project Navigator)
2. Go to **Build Settings** tab
3. Search for "info.plist"
4. Under **Packaging**, set **Info.plist File** to:
   ```
   TypePilot/Info.plist
   ```

### Step 4: Set Deployment Target

1. Select **TypePilot** target
2. Go to **General** tab
3. Under **Deployment Info**, set **Minimum Deployments** to: **macOS 13.0**

### Step 5: Disable App Sandbox (Development Only)

1. Select **TypePilot** target
2. Go to **Signing & Capabilities** tab
3. If you see **App Sandbox**, click the "-" button to remove it
4. If prompted, confirm removal

> **Note**: This is for development only. For production, you'll need to configure sandbox entitlements.

### Step 6: Configure Code Signing

1. Still in **Signing & Capabilities**
2. Check **Automatically manage signing**
3. Select your **Team** from dropdown
4. Xcode will provision the app automatically

### Step 7: Clean and Build

1. Clean build folder: **Product → Clean Build Folder** (or press `⇧⌘K`)
2. Build project: **Product → Build** (or press `⌘B`)
3. Wait for build to complete

Expected output in console:
```
Build Succeeded
```

If you see errors, refer to the Troubleshooting section below.

## Running the App

### First Launch

1. Click **Run** button (or press `⌘R`)
2. The app will launch but **won't show a window** (this is correct!)
3. Look for the **text bubble icon** in your menu bar (top-right area)
4. Click the icon to open the menu

### Grant Accessibility Permission

On first run, you'll see a system dialog:

1. macOS will say: **"TypePilot would like to control this computer using accessibility features"**
2. Click **"Open System Settings"**
3. In System Settings:
   - Navigate to **Privacy & Security → Accessibility**
   - Find **TypePilot** in the list
   - Toggle it **ON**
4. **Restart TypePilot** from Xcode

### Verify Everything Works

1. Click TypePilot icon in menu bar
2. You should see:
   - ✅ **"Ollama connected ✓"** (green indicator)
   - List of transformation options
   - All buttons should be enabled

If you see "Ollama unavailable" (red indicator), ensure `ollama serve` is running.

## Testing the App

### Test via Menu Bar

1. Open any text editor (TextEdit, Notes, Slack, etc.)
2. Type some text: `this is a test message`
3. Select the text
4. Click TypePilot icon in menu bar
5. Click **"Rephrase"**
6. Wait a few seconds
7. The text should be replaced with a rephrased version

### Test via Hotkey

1. In any app, select some text
2. Press `⌘⌥R` (Command + Option + R)
3. Wait for the text to be replaced

Other hotkeys:
- `⌘⌥F` - Make Formal
- `⌘⌥G` - Fix Grammar

## Troubleshooting

### Build Errors

#### "Cannot find 'TextTransformation' in scope"

**Solution**: Files not added to target
1. Select all Swift files in Project Navigator
2. Check **TypePilot** in Target Membership (File Inspector)
3. Clean and rebuild

#### "Missing Info.plist"

**Solution**: Set Info.plist path
1. Select TypePilot target → Build Settings
2. Search "info.plist"
3. Set path to: `TypePilot/Info.plist`

#### "MenuBarExtra is only available in macOS 13.0 or newer"

**Solution**: Update deployment target
1. Select TypePilot target → General
2. Set Minimum Deployments to: **macOS 13.0**

### Runtime Issues

#### App Icon Not in Menu Bar

**Possible causes**:
1. App might be in Dock instead
   - **Fix**: Verify `LSUIElement = true` in Info.plist
2. App crashed on launch
   - **Fix**: Check Xcode console for errors

#### "Ollama unavailable" Error

**Solutions**:
1. Start Ollama: `ollama serve` in terminal
2. Verify it's running: `curl http://localhost:11434/api/tags`
3. Check model is installed: `ollama list`

#### Hotkeys Don't Work

**Solutions**:
1. Verify Accessibility permission is granted
2. Restart the app after granting permission
3. Check for conflicting hotkeys in other apps
4. Try triggering from menu bar first to ensure basic functionality works

#### "No text selected" Error

**Solutions**:
1. Ensure text is actually selected in another app
2. Verify Accessibility permission is granted
3. Some apps (like Terminal) may require additional permissions

#### Text Not Replaced

**Solutions**:
1. Check Accessibility permission
2. Try "Copy to Clipboard" mode first (click menu option while holding `Option`)
3. Some apps may not support programmatic paste

### Permission Issues

#### Accessibility Permission Dialog Doesn't Appear

**Solution**: Manually open System Settings
1. Go to **System Settings → Privacy & Security → Accessibility**
2. Click the **"+"** button
3. Navigate to your built app (usually in `~/Library/Developer/Xcode/DerivedData/`)
4. Add and enable it

#### App Keeps Asking for Permission

**Solution**: Code signature changed
1. Happens after rebuilding during development
2. Remove old entry from Accessibility list
3. Add new entry
4. Consider creating a stable build for daily use

## Daily Usage

Once set up, here's your workflow:

### Starting the App

1. Ensure Ollama is running (one time per system restart):
   ```bash
   ollama serve
   ```

2. Launch TypePilot from Xcode or Applications folder

3. Verify menu bar icon appears with green checkmark

### Using the App

**Quick Rephrase**: Select text → `⌘⌥R`

**Other Transformations**: Select text → Click menu bar icon → Choose option

**Check Status**: Click menu bar icon to see current status

## Next Steps

Once everything is working:

1. ✅ Try different transformation types
2. ✅ Test in different applications (Slack, Email, etc.)
3. ✅ Experiment with different text lengths
4. ✅ Try different Ollama models (see QUICK_REFERENCE.md)
5. ✅ Read ARCHITECTURE.md to understand the code structure
6. ✅ Make customizations (add transformations, change hotkeys)

## Production Build

For daily use without Xcode:

1. In Xcode: **Product → Archive**
2. **Distribute App → Copy App**
3. Save to Applications folder
4. Add to Login Items (System Settings → General → Login Items)

## Getting Help

If you encounter issues:

1. Check Xcode console for error messages
2. Verify Ollama is running: `ollama list`
3. Check Accessibility permission is still granted
4. Review TROUBLESHOOTING section in README.md
5. Try clean build and restart

## Success Checklist

Before considering setup complete:

- [ ] Ollama installed and running
- [ ] Model downloaded (llama3.2:1b)
- [ ] Project builds without errors
- [ ] App icon appears in menu bar
- [ ] Accessibility permission granted
- [ ] "Ollama connected ✓" shown in menu
- [ ] Can rephrase text via menu bar
- [ ] Hotkeys work (⌘⌥R)
- [ ] Text is properly replaced in other apps

**Congratulations! TypePilot is ready to use! 🎉**
