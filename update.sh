#!/usr/bin/env bash
# Easy update: re-download the latest TBlood release.
set -euo pipefail
echo "Updating TBlood..."
curl -fsSL https://raw.githubusercontent.com/sudu-mahaththaya/TBlood/main/install.sh | bash
echo "TBlood updated. Restart the app if it is running."
