#!/bin/bash

set -e  # Exit on error

echo "Building Authy..."

# Build the Flutter app
flutter build linux --release

# Define installation paths
INSTALL_DIR="$HOME/.local/share/authy"
DESKTOP_FILE="$HOME/.local/share/applications/authy.desktop"
BINARY_PATH="$INSTALL_DIR/authy"

echo "Installing to $INSTALL_DIR..."

# Remove old installation if it exists
if [ -d "$INSTALL_DIR" ]; then
    echo "Removing previous installation..."
    rm -rf "$INSTALL_DIR"
fi

# Create installation directory
mkdir -p "$INSTALL_DIR"

# Copy the built app
cp -r build/linux/x64/release/bundle/* "$INSTALL_DIR/"

echo "Creating desktop entry..."

# Remove old desktop file if it exists
if [ -f "$DESKTOP_FILE" ]; then
    rm "$DESKTOP_FILE"
fi

# Create desktop entry
cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Authy
Comment=TOTP Authenticator App
Exec=$BINARY_PATH %u
Icon=$INSTALL_DIR/data/flutter_assets/assets/icons/icon.png
Terminal=false
Categories=Utility;Security;
MimeType=x-scheme-handler/authy;
StartupWMClass=authy
EOF

# Make the binary executable
chmod +x "$BINARY_PATH"

echo "Updating desktop database..."

# Update desktop database
update-desktop-database "$HOME/.local/share/applications/" 2>/dev/null || true

echo ""
echo "========================================="
echo "Installation complete!"
echo "========================================="
echo "Installation directory: $INSTALL_DIR"
echo "Desktop file: $DESKTOP_FILE"
echo "========================================="