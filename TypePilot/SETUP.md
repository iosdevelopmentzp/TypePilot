# Xcode Project Configuration Guide

To properly configure the TypePilot project in Xcode, follow these steps:

## 1. Add Info.plist to Target

1. Open the Xcode project
2. Select the **TypePilot** target
3. Go to **Build Settings**
4. Search for "Info.plist"
5. Set **Info.plist File** to: `TypePilot/Info.plist`

## 2. Disable App Sandbox (for development)

1. Select the **TypePilot** target
2. Go to **Signing & Capabilities** tab
3. If **App Sandbox** is enabled, click the "-" button to remove it
4. This allows unrestricted access to Accessibility API during development

> **Note**: For App Store distribution, you'll need to enable sandbox and request specific entitlements.

## 3. Configure Deployment Target

1. Select the **TypePilot** target
2. Go to **General** tab
3. Set **Minimum Deployments** to **macOS 13.0** or higher (required for MenuBarExtra)

## 4. Add Files to Target

Ensure all new files are added to the target:

1. In Xcode's Project Navigator, select each new Swift file
2. In the File Inspector (right panel), ensure **TypePilot** target is checked

Files that should be included:
- All files in `Core/` directory
- All files in `Infrastructure/` directory
- All files in `Common/` directory
- `Info.plist`

## 5. Code Signing

1. Select the **TypePilot** target
2. Go to **Signing & Capabilities**
3. Enable **Automatically manage signing**
4. Select your **Team**

## 6. Build Settings

Verify these settings in **Build Settings**:

- **Swift Language Version**: Swift 5
- **macOS Deployment Target**: 13.0
- **Product Bundle Identifier**: com.yourname.TypePilot (or your preference)

## 7. Privacy Descriptions

The Info.plist already includes required privacy descriptions:
- `NSAppleEventsUsageDescription` - For sending keyboard events
- `NSAccessibilityUsageDescription` - For reading/writing selected text

## 8. Remove ContentView.swift (Optional)

Since we're not using the default ContentView anymore, you can:
1. Select `ContentView.swift` in Project Navigator
2. Press Delete
3. Choose "Move to Trash"

## After Configuration

1. Clean build folder: **Product → Clean Build Folder** (⇧⌘K)
2. Build project: **Product → Build** (⌘B)
3. Run project: **Product → Run** (⌘R)

## First Run Checklist

When you run the app for the first time:

1. ✅ App icon should appear in the menu bar (text bubble icon)
2. ✅ Clicking icon shows the menu with transformation options
3. ✅ macOS will prompt for Accessibility permission - click "Open System Settings"
4. ✅ In System Settings, enable TypePilot in Privacy & Security → Accessibility
5. ✅ Restart the app
6. ✅ Ensure Ollama is running (`ollama serve` in terminal)
7. ✅ Status should show "Ollama connected ✓"

## Adding Files via Xcode GUI

If you prefer adding files through Xcode:

1. Right-click on `TypePilot` folder in Project Navigator
2. Select **New File...**
3. Choose **Swift File**
4. Save in appropriate directory following the architecture structure
5. Ensure **TypePilot** target is checked

## Common Issues

### "Missing Info.plist"
- Verify Info.plist path in Build Settings
- Path should be relative to project root: `TypePilot/Info.plist`

### "Files not compiling"
- Select each Swift file
- Check File Inspector → Target Membership
- Ensure **TypePilot** is checked

### "MenuBarExtra not available"
- Verify macOS Deployment Target is 13.0+
- Check Swift language version is 5.0+

### "App shows in Dock"
- Verify `LSUIElement` is set to `true` in Info.plist
- Clean and rebuild project
