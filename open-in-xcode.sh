#!/bin/bash

# Inkwell - Quick Start Script
# This script will open the project in Xcode

echo "🚀 Opening Inkwell in Xcode..."
echo ""
echo "📝 IMPORTANT: After Xcode opens, you need to:"
echo "   1. Right-click 'Diary' folder in Project Navigator"
echo "   2. Select 'Add Files to Diary...'"
echo "   3. Navigate to and select these folders:"
echo "      - Models/"
echo "      - Views/"
echo "      - ViewModels/"
echo "      - Services/"
echo "      - Utilities/"
echo "   4. Ensure 'Diary' target is checked"
echo "   5. Click 'Add'"
echo ""
echo "   Then press Cmd+B to build!"
echo ""
echo "📚 See SETUP.md for detailed instructions"
echo ""

# Open Xcode project
open Diary.xcodeproj

echo "✅ Xcode should be opening now..."
