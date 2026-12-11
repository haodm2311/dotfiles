#!/bin/sh
# Sync Rex's look (theme, glass, transparency/blur, sidebar, panes, padding)
# between Macs through dotfiles. Keybindings live in init.lua, next to this.
#
#   rex-appearance.sh save    # copy this Mac's Rex appearance into appearance.plist
#   rex-appearance.sh apply   # write appearance.plist into Rex (quits and reopens Rex)
#
# Only appearance keys are touched; sessions, servers, window positions and
# Remote Control are left alone. Glass and transparency need macOS 26+.
set -eu

dir="$(cd "$(dirname "$0")" && pwd -P)"
plist="$dir/appearance.plist"
domain=com.superlogical.rex
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

keys='appearance lightThemeID darkThemeID customThemes interfaceStyle usesPaneGlass
usesAdvancedCustomization experiments.isAdvancedAppearanceEnabled prefersSampledPaneRim
windowTransparencyPercent windowBlurPercent windowSaturationPercent windowBrightnessPercent
sidebarPosition sidebarCollapsed tabStyle tabBarEdge toolbarBehavior tabIconTintMode shellIconTheme
paneDensity paneHeaderVisibility showsPaneHeaders showsActivePaneBorder activePaneBorderColor
activePaneBorderTransition terminalPaddingX terminalPaddingY terminalCursorStyle
terminalCursorBlinkIntervalMilliseconds terminalCursorBlinkUsesCustomInterval terminalSmoothScrolling
cursorShadersEnabled cursorShader smoothResizeQuietsCursorTrails'

case "${1:-}" in
save)
  defaults export "$domain" "$tmp/current.plist"
  KEYS="$keys" python3 -I - "$tmp/current.plist" "$plist" <<'EOF'
import os, plistlib, sys
cur = plistlib.load(open(sys.argv[1], "rb"))
out = {f"Workspace.{k}": cur[f"Workspace.{k}"] for k in os.environ["KEYS"].split() if f"Workspace.{k}" in cur}
plistlib.dump(out, open(sys.argv[2], "wb"))
print(f"Saved {len(out)} settings to {sys.argv[2]}")
EOF
  ;;
apply)
  [ -f "$plist" ] || { echo "Missing $plist" >&2; exit 1; }
  was_running=false
  if pgrep -xq Rex; then
    was_running=true
    echo "Quitting Rex so it picks up the settings..."
    osascript -e 'tell application "Rex" to quit'
    while pgrep -xq Rex; do sleep 0.5; done
  fi
  defaults export "$domain" "$tmp/current.plist" 2>/dev/null || plutil -create xml1 "$tmp/current.plist"
  python3 -I - "$tmp/current.plist" "$plist" "$tmp/merged.plist" <<'EOF'
import plistlib, sys
cur = plistlib.load(open(sys.argv[1], "rb"))
new = plistlib.load(open(sys.argv[2], "rb"))
cur.update(new)
plistlib.dump(cur, open(sys.argv[3], "wb"))
print(f"Applying {len(new)} settings")
EOF
  defaults import "$domain" "$tmp/merged.plist"
  if $was_running; then open -a Rex; fi
  echo "Done."
  ;;
*)
  echo "usage: $0 save|apply" >&2
  exit 2
  ;;
esac
