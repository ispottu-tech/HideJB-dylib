# HideJB — Advanced Jailbreak Detection Bypass

## Features

### 10 Bypass Categories (All Toggleable)

1. **File System** — Hooks `stat`, `lstat`, `access`, `open`, `fopen`, `opendir` to hide 85+ jailbreak-related paths
2. **NSFileManager** — Hooks `fileExistsAtPath:`, `isReadableFileAtPath:`, `contentsOfDirectoryAtPath:` to filter JB files
3. **URL Schemes** — Blocks `cydia://`, `sileo://`, `zbra://`, `filza://`, `activator://`, `undecimus://`
4. **Dyld Images** — Hides loaded JB dylibs from `_dyld_image_count` and `_dyld_get_image_name`
5. **Sandbox** — Blocks `fork()`, `system()`, `popen()`, `posix_spawn()` for JB paths
6. **Sysctl** — Removes `P_TRACED` flag from process info (anti-debug bypass)
7. **Environment Variables** — Hides `DYLD_INSERT_LIBRARIES`, `_MSSafeMode`, etc.
8. **Dlopen/Dladdr** — Blocks loading JB libraries and spoofs `dladdr` info
9. **Symlinks** — Hides JB-related `readlink` and `realpath` results
10. **String Detection** — Intercepts `NSString rangeOfString:` for JB keywords

### Floating Control Panel

- AssistiveTouch-style draggable button
- Auto-snaps to screen edges
- Expandable panel with toggle switches for each category
- Master on/off switch
- Pass-through touches (doesn't block app interaction)
- Dark theme matching iOS aesthetic

## Build

```bash
export THEOS=/home/runner/theos
cd ios-tweak/HideJB
make package
```

## Install

Copy the `.deb` from `packages/` to your device and install via Filza or SSH:

```bash
dpkg -i com.hidejb.tweak_1.0.0_iphoneos-arm.deb
killall -9 SpringBoard
```

## Architecture

- `Tweak.xm` — All jailbreak bypass hooks (10 categories)
- `FloatingPanel.xm` — Floating UI control panel
- `HideJB.plist` — Injection filter (loads into all UIKit apps)
- `control` — Debian package metadata
- `Makefile` — Theos build configuration

## Targets

- **Architectures**: arm64, arm64e
- **Minimum iOS**: 14.0
- **SDK**: 16.4
- **Dependencies**: MobileSubstrate (CydiaSubstrate)
