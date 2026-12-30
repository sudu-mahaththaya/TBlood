#!/usr/bin/env bash
set -euo pipefail
REPO="sudu-mahaththaya/TBlood"
ASSET="throne-blood-linux-x64"
INSTALL_DIR="${HOME}/.local/bin"
mkdir -p "$INSTALL_DIR"
URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
echo "Downloading TBlood..."
curl -fsSL "$URL" -o "$INSTALL_DIR/tblood"
chmod +x "$INSTALL_DIR/tblood"
echo "Installed to $INSTALL_DIR/tblood"
echo "Make sure $INSTALL_DIR is in your PATH."
