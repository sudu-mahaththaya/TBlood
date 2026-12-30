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

# Install sing-box core if missing
if ! command -v sing-box >/dev/null 2>&1 && [ ! -x "$INSTALL_DIR/sing-box" ]; then
  echo "Downloading sing-box core..."
  SB_VER="1.14.12"
  curl -fsSL "https://github.com/SagerNet/sing-box/releases/download/v${SB_VER}/sing-box-${SB_VER}-linux-amd64.tar.gz" -o /tmp/sb.tar.gz
  tar -xzf /tmp/sb.tar.gz -C /tmp
  cp /tmp/sing-box-${SB_VER}-linux-amd64/sing-box "$INSTALL_DIR/sing-box"
  chmod +x "$INSTALL_DIR/sing-box"
  cp /tmp/sing-box-${SB_VER}-linux-amd64/libcronet.so "$HOME/.local/lib/" 2>/dev/null || true
  rm -f /tmp/sb.tar.gz
  echo "Installed sing-box to $INSTALL_DIR/sing-box"
fi

ICON_DIR="$HOME/.local/share/icons"
APP_DIR="$HOME/.local/share/applications"
mkdir -p "$ICON_DIR" "$APP_DIR"
curl -fsSL "https://raw.githubusercontent.com/sudu-mahaththaya/TBlood/main/docs/img/logo.jpg" -o "$ICON_DIR/tblood.jpg" 2>/dev/null || true
cat > "$APP_DIR/tblood.desktop" <<EOF
[Desktop Entry]
Name=TBlood
Exec=$INSTALL_DIR/tblood
Icon=$ICON_DIR/tblood.jpg
Type=Application
Terminal=false
Categories=Network;
EOF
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
