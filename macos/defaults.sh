#!/bin/bash
# macOS settings that are easier to keep in a script than to click through
# System Settings. Safe to re-run: `defaults write` is idempotent.
#
# Revert one setting:  defaults delete <domain> <key>
# Revert everything:   re-enable it in System Settings, or log out/in.
set -euo pipefail

section() { printf '\n\033[1m%s\033[0m\n' "$1"; }

set_bool()   { _set "$1" "$2" -bool   "$3"; }
set_int()    { _set "$1" "$2" -int    "$3"; }
set_string() { _set "$1" "$2" -string "$3"; }

_set() {
	local domain=$1 key=$2 type=$3 value=$4
	if defaults write "$domain" "$key" "$type" "$value" 2>/dev/null; then
		printf '  set   %-45s %s\n' "$domain $key" "$value"
	else
		printf '  skip  %-45s %s\n' "$domain $key" "$value"
	fi
}

# ── Finder ────────────────────────────────────────────────────
section "Finder"
set_bool com.apple.finder AppleShowAllExtensions true
set_bool com.apple.finder AppleShowAllFiles true        # toggle any time with ⌘⇧.
set_bool com.apple.finder ShowPathbar true
set_bool com.apple.finder ShowStatusBar true
set_bool com.apple.finder _FXShowPosixPathInTitle true
set_bool com.apple.finder QuitMenuItem true
set_bool com.apple.finder _FXSortFoldersFirst true
set_string com.apple.finder FXDefaultSearchScope SCcf   # search the current folder
set_string com.apple.finder NewWindowTarget PfHm        # new windows open Home

# No .DS_Store files on network and USB volumes
set_bool com.apple.desktopservices DSDontWriteNetworkStores true
set_bool com.apple.desktopservices DSDontWriteUSBStores true

# ── Dock and Mission Control ──────────────────────────────────
section "Dock and Mission Control"
set_bool com.apple.dock show-recents false
set_bool com.apple.dock minimize-to-application true
set_bool com.apple.dock mru-spaces false               # don't reorder Spaces by use

# ── Keyboard ──────────────────────────────────────────────────
section "Keyboard"
# Fast key repeat. Raise these if it feels too twitchy.
set_int NSGlobalDomain KeyRepeat 2
set_int NSGlobalDomain InitialKeyRepeat 15
# Holding a key repeats it instead of opening the accent picker.
# Delete this line if you type accents with press-and-hold.
set_bool NSGlobalDomain ApplePressAndHoldEnabled false

# No smart quotes, dashes, periods, capitalisation or autocorrect
set_bool NSGlobalDomain NSAutomaticCapitalizationEnabled false
set_bool NSGlobalDomain NSAutomaticSpellingCorrectionEnabled false
set_bool NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled false
set_bool NSGlobalDomain NSAutomaticDashSubstitutionEnabled false
set_bool NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled false

# ── Pointer ───────────────────────────────────────────────────
section "Pointer"
# Linear pointer movement, no acceleration. Same switch as
# System Settings → Mouse → Advanced → Pointer acceleration.
# macOS 14+. It is global: per-device settings and scroll acceleration
# are what LinearMouse adds on top.
set_bool NSGlobalDomain com.apple.mouse.linear true

# ── Trackpad ──────────────────────────────────────────────────
section "Trackpad"
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
	set_bool "$domain" Clicking true                    # tap to click
	set_bool "$domain" TrackpadThreeFingerDrag true     # drag with three fingers
done

# ── Dialogs and Quick Look ────────────────────────────────────
section "Dialogs and Quick Look"
set_bool NSGlobalDomain NSNavPanelExpandedStateForSaveMode true
set_bool NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 true
set_bool NSGlobalDomain PMPrintingExpandedStateForPrint true
set_bool NSGlobalDomain PMPrintingExpandedStateForPrint2 true
set_bool com.apple.finder QLEnableTextSelection true     # select text in Quick Look

# ── Screenshots ───────────────────────────────────────────────
section "Screenshots"
mkdir -p "$HOME/Pictures/Screenshots"
set_string com.apple.screencapture location "$HOME/Pictures/Screenshots"
set_bool   com.apple.screencapture disable-shadow true

# ── Restart affected apps ─────────────────────────────────────
section "Restarting affected apps"
for app in Finder Dock SystemUIServer; do
	killall "$app" 2>/dev/null || true
done
echo "  done"
