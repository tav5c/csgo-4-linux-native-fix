#!/usr/bin/env bash
# csgo-4-linux-native-fix
# https://github.com/tav5c/csgo-4-linux-native-fix

set -e

GAME_DIR="$HOME/.local/share/Steam/steamapps/common/csgo legacy"
BIN64_DIR="$GAME_DIR/bin/linux64"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BOLD='\033[1m'; NC='\033[0m'
ok()   { echo -e "${GREEN}[✔]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
fail() { echo -e "${RED}[✘]${NC} $*"; exit 1; }

echo -e "\n${BOLD}csgo-4-linux-native-fix${NC}\n"

# ── verify game ───────────────────────────────────────────────────────────────
[[ -d "$GAME_DIR" ]]          || fail "Game not found at: $GAME_DIR\n   Install CS:GO legacy (AppID 4465480) in Steam first."
[[ -f "$GAME_DIR/csgo_linux64" ]] || fail "csgo_linux64 binary missing. Verify game files in Steam."
ok "Game found"

# ── install gperftools ────────────────────────────────────────────────────────
echo "Checking gperftools..."
if command -v pacman &>/dev/null; then
    pacman -Q gperftools &>/dev/null || sudo pacman -S --noconfirm gperftools
elif command -v apt-get &>/dev/null; then
    dpkg -l libgoogle-perftools4 &>/dev/null 2>&1 || \
    dpkg -l libgoogle-perftools4t64 &>/dev/null 2>&1 || \
        sudo apt-get install -y libgoogle-perftools4 2>/dev/null || \
        sudo apt-get install -y libgoogle-perftools4t64
elif command -v dnf &>/dev/null; then
    rpm -q gperftools-libs &>/dev/null || sudo dnf install -y gperftools-libs
elif command -v zypper &>/dev/null; then
    rpm -q libgoogle-perftools4 &>/dev/null || sudo zypper install -y libgoogle-perftools4
else
    warn "Unknown package manager — install gperftools manually, then re-run."
fi
ok "gperftools present"

# ── fix tcmalloc ──────────────────────────────────────────────────────────────
echo "Fixing tcmalloc..."
TCMALLOC_SRC=""
for candidate in \
    /usr/lib/libtcmalloc_minimal.so.4.* \
    /usr/lib64/libtcmalloc_minimal.so.4.* \
    /usr/lib/x86_64-linux-gnu/libtcmalloc_minimal.so.4.*; do
    if [[ -f "$candidate" ]] && file "$candidate" | grep -q "ELF 64-bit"; then
        TCMALLOC_SRC="$candidate"
        break
    fi
done
[[ -z "$TCMALLOC_SRC" ]] && fail "64-bit libtcmalloc not found. Install gperftools and re-run."

rm -f "$BIN64_DIR/libtcmalloc_minimal.so.0"
cp "$TCMALLOC_SRC" "$BIN64_DIR/libtcmalloc_minimal.so.0"
ok "tcmalloc → bin/linux64/libtcmalloc_minimal.so.0 ($(basename "$TCMALLOC_SRC"))"

# ── done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}Done.${NC}"
echo ""
echo -e "${BOLD}Steam launch options:${NC}"
echo -e "   ${YELLOW}SDL_VIDEODRIVER=x11 %command% -nopanorama +fps_max 0${NC}"
echo ""
echo "   Properties → General → Launch Options"
echo "   Properties → Compatibility → leave UNCHECKED (no Proton, no Scout)"
echo ""
echo "Notes:"
echo "  • The ELFCLASS32 overlay warnings in the log are harmless, ignore them"
echo "  • Re-run this script if the game breaks after a Steam update"
echo "  • Do NOT use mkdir/chattr tricks on panorama/code.pbin — it will break the game"
echo ""