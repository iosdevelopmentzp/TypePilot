#!/bin/bash

# TypePilot Setup Script
# Installs Ollama and required LLM model for TypePilot

set -e  # Exit on error

echo "🚀 TypePilot Setup Script"
echo "========================"
echo ""

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "❌ Error: Homebrew is not installed"
    echo "Please install Homebrew first: https://brew.sh"
    exit 1
fi

echo "✅ Homebrew found"
echo ""

# Check if Ollama is already installed
if command -v ollama &> /dev/null; then
    echo "✅ Ollama is already installed"
else
    echo "📦 Installing Ollama..."
    brew install ollama
    echo "✅ Ollama installed successfully"
fi

echo ""

# Start Ollama service
echo "🔄 Starting Ollama service..."
brew services start ollama

echo "⏳ Waiting for Ollama to start (5 seconds)..."
sleep 5

# Check if Ollama is running
if curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo "✅ Ollama service is running"
else
    echo "⚠️  Warning: Ollama service might not be running"
    echo "   Try manually: brew services restart ollama"
fi

echo ""

# Check if model is already downloaded
if ollama list | grep -q "llama3.1:8b"; then
    echo "✅ Model llama3.1:8b is already installed"
else
    echo "📥 Downloading llama3.1:8b model (4.9 GB)..."
    echo "   This may take several minutes depending on your internet speed..."
    ollama pull llama3.1:8b
    echo "✅ Model downloaded successfully"
fi

echo ""
echo "🎉 Setup Complete!"
echo ""
echo "📋 Summary:"
ollama list
echo ""
echo "🎯 Next Steps:"
echo "1. Open TypePilot.xcodeproj in Xcode"
echo "2. Press ⌘R to run the app"
echo "3. Grant Accessibility permissions when prompted"
echo "4. Click the menu bar icon to start transforming text!"
echo ""
echo "💡 Tip: Select text anywhere, click TypePilot icon, choose transformation"
echo ""
