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
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
      if [ -f "$rc" ] && ! grep -q "$INSTALL_DIR" "$rc"; then
        printf '\nexport PATH="%s:$PATH"\n' "$INSTALL_DIR" >> "$rc"
      fi
    done
    export PATH="$INSTALL_DIR:$PATH"
    echo "Added $INSTALL_DIR to PATH. Restart your shell or run: export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
