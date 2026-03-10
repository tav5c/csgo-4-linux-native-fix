Native CS:GO Legacy (AppID 4465480) on Linux. Full VAC. No Proton, no VM, No Linux Runtime.

---

When Valve archived CS:GO into its own AppID (4465480) and pushed CS2, the Linux build quietly broke. The depot ships both 32-bit (`bin/`) and 64-bit (`bin/linux64/`) engine libraries, but the `libtcmalloc_minimal.so.0` in `bin/linux64/` is either missing or built against a glibc version that modern distros dropped. The 64-bit binary loads it at startup, fails, and dies before a window ever opens.

The fix is one file: copy a working 64-bit tcmalloc from your system into `bin/linux64/` so if you're hitting this you'll see one of these:

```
csgo_linux64: error while loading shared libraries: libtcmalloc_minimal.so.0: cannot open shared object file
```
```
csgo.sh: line 98: Segmentation fault
```

The `ELFCLASS32` errors for `gameoverlayrenderer.so` that flood the log are harmless Steam overlay noise, nothing to do with this.

Running it through Proton works but you lose native VAC — you end up limited to unranked/unsecured servers (even tho its dead) possibly worse graphics too !. The native binary has full VAC, it just needs this one library.

---

## Setup

Install gperftools if you don't have it:

| Distro | Command |
|--------|---------|
| Arch / CachyOS / Manjaro | `sudo pacman -S gperftools` |
| Ubuntu 22.04 / Debian 12 / Pop!\_OS | `sudo apt install libgoogle-perftools4` |
| Ubuntu 24.04+ / Debian 13+ | `sudo apt install libgoogle-perftools4t64` |
| Fedora / RHEL | `sudo dnf install gperftools-libs` |
| openSUSE | `sudo zypper install libtcmalloc_minimal4` |

Package names other than Arch could be wrong do your own research about this if that didn't work

Then run the fix:

```bash
git clone https://github.com/tav5c/csgo-4-linux-native-fix
cd csgo-4-linux-native-fix
chmod +x fix.sh && ./fix.sh
```

Steam launch options : (+fps_max 0 is optional)

```
SDL_VIDEODRIVER=x11 %command% -nopanorama +fps_max 0
```

Under Properties → Compatibility — leave it **unchecked**. No Proton, no Steam Linux Runtime.

`SDL_VIDEODRIVER=x11` is needed on Wayland — the bundled SDL2 predates Wayland support so you push it through XWayland. On X11 you can drop it. `-nopanorama` skips the Panorama UI layer and sidesteps any `code.pbin` issues. (MIGHT drop too)

---

## Manual fix

If the script doesn't work, here's the two-liner:

```bash
# find your tcmalloc (verify the output says "ELF 64-bit")
find /usr/lib /usr/lib64 /usr/lib/x86_64-linux-gnu -name "libtcmalloc_minimal.so.4*" 2>/dev/null

# copy it in
cp /usr/lib/libtcmalloc_minimal.so.4.x.x \
   "$HOME/.local/share/Steam/steamapps/common/csgo legacy/bin/linux64/libtcmalloc_minimal.so.0"
```

---

## Undo

```bash
./undo.sh
```

Removes the tcmalloc copy. Verify game files in Steam to restore the original broken state. Re-run `fix.sh` to re-apply (consider reinstalling if that didn't work)

---

## VAC

After launch your Steam logs should show:

```
AuthStatus (steamid:...):  OK  (OK)
SDR RelayNetworkStatus:  avail=OK  config=OK  anyrelay=OK
```

Or open console in-game → `status` on any server → look for `VAC secure`.

---

## Things that break it

Tested during development — avoid these:

- `mkdir -p panorama/code.pbin` — corrupts game state that survives reinstall
- `chattr +i` on code.pbin — same
- Editing `csgo/steam.inf` version numbers — Steam overwrites on every launch, no effect (could be a quirk but keep an eye on it)

---

## Tested on

| Distro | GPU | Driver | Session | Result |
|--------|-----|--------|---------|--------|
| CachyOS rolling (2026-03) | RTX 4060 | NVIDIA 590.48 open | Hyprland / Wayland | ✅ VAC |

Working on your setup? PR
---