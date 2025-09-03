#!/bin/bash

# Rhythm CLI Installation Script

echo "Installing Rhythm CLI..."

# Compile the executable
echo "Compiling rhythm..."
cd rhythm_cli
dart compile exe bin/rhythm_cli.dart -o rhythm

# Check if compilation succeeded
if [ ! -f "rhythm" ]; then
    echo "Error: Compilation failed"
    exit 1
fi

echo "Compilation successful!"
echo ""
echo "To complete installation, run:"
echo "  sudo cp rhythm_cli/rhythm /usr/local/bin/rhythm"
echo ""
echo "Or add to your PATH by adding this line to your ~/.zshrc or ~/.bashrc:"
echo "  export PATH=\"\$PATH:$PWD\""
echo ""
echo "Then you can use 'rhythm' from anywhere!"