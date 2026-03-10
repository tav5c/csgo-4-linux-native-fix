#!/usr/bin/env bash
# csgo-4-linux-native-fix — undo
# https://github.com/tav5c/csgo-4-linux-native-fix

set -e

GAME_DIR="$HOME/.local/share/Steam/steamapps/common/csgo legacy"
BIN64_DIR="$GAME_DIR/bin/linux64"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BOLD='\033[1m'; NC='\033[0m'
ok()   { echo -e "${GREEN}[✔]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
fail() { echo -e "${RED}[✘]${NC} $*"; exit 1; }

echo -e "\n${BOLD}csgo-4-linux-native-fix — undo${NC}\n"

[[ -d "$GAME_DIR" ]] || fail "Game not found: $GAME_DIR"

TCMALLOC="$BIN64_DIR/libtcmalloc_minimal.so.0"
if [[ -f "$TCMALLOC" ]]; then
    rm -f "$TCMALLOC"
    ok "Removed bin/linux64/libtcmalloc_minimal.so.0"
else
    warn "bin/linux64/libtcmalloc_minimal.so.0 not found — already clean"
fi

echo ""
echo -e "${GREEN}${BOLD}Done.${NC}"
echo ""
echo "Run: Steam → right-click CS:GO legacy → Verify integrity of game files"
echo "     to restore the original (broken) tcmalloc."
echo ""
warn "Game won't launch natively again until you re-run fix.sh."
echo ""
