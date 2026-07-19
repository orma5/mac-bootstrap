#!/bin/bash
# ============================================================================
#  macOS workstation bootstrap  (PUBLIC entry point — orma5)
# ============================================================================
#  Fresh Mac -> fully-configured environment via chezmoi + 1Password.
#
#  This repo is PUBLIC so a clean machine can run it with one curl:
#    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/orma5/mac-bootstrap/main/bootstrap.sh)"
#
#  It installs the prerequisites, authenticates GitHub, and hands off to the
#  PRIVATE po-fw/workstation-setup repo via `chezmoi init --apply`.
#
#  --------------------------------------------------------------------------
#  BEFORE YOU START: have your 1Password Secret Key to hand (Emergency Kit PDF
#  or your phone's already-signed-in 1Password) — it is NOT on a wiped machine.
#  The script installs the 1Password app and then PAUSES so you can sign in and
#  enable CLI integration + the SSH agent. (The Footway VPN is set up later in
#  the run — you only confirm the profile import.)
#  GitHub then authenticates automatically from your po-fw token in 1Password;
#  you're only asked to log in if that token can't be read.
#  --------------------------------------------------------------------------
# ============================================================================
set -euo pipefail

PRIVATE_REPO="po-fw/workstation-setup"
log()  { printf "\033[1;34m[bootstrap]\033[0m %s\n" "$1"; }
warn() { printf "\033[1;33m[bootstrap]\033[0m %s\n" "$1"; }

# 1. Xcode Command Line Tools
if ! xcode-select -p >/dev/null 2>&1; then
    log "Installing Xcode Command Line Tools (accept the GUI prompt)..."
    xcode-select --install || true
    until xcode-select -p >/dev/null 2>&1; do sleep 20; done
fi

# 2. Homebrew
if ! command -v brew >/dev/null 2>&1; then
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
[[ -x /usr/local/bin/brew   ]] && eval "$(/usr/local/bin/brew shellenv)"

# 3. Bootstrap tools + 1Password (app installed here so you can sign in below)
log "Installing chezmoi, gh, 1Password (app + CLI)..."
brew install chezmoi gh
brew install --cask 1password 1password-cli

# 4. 1Password sign-in pause — the app is installed; set it up before we use `op`.
open -a "1Password" 2>/dev/null || true
cat <<'MANUAL'

------------------------------------------------------------------
1Password is now installed. Before continuing, in the desktop app:
  1. Sign in (use your Secret Key from your Emergency Kit / phone), then enable
     Settings > Developer > "Integrate with 1Password CLI"  = ENABLED
     Settings > Developer > "Use the SSH agent"             = ENABLED
       (first run only: if the SSH-agent setup offers to edit ~/.ssh/config,
        DECLINE it and don't import keys — this setup manages SSH config itself.)
The Footway VPN is set up later in the run — you'll just confirm a profile import.
Anything not ready yet is skipped with a warning and can be re-run later.
------------------------------------------------------------------

MANUAL
read -rp "Press Enter once 1Password is signed in (CLI integration + SSH agent enabled)... " </dev/tty

# 5. Authenticate GitHub for the private-repo clone — unattended, via the po-fw
#    PAT in 1Password (pinned by item ID so a rename can't break it). Falls back
#    to an interactive login only if the token can't be read.
PO_FW_REF="op://Footway/milyolg22kxbhh667dt5wnfplm/token"
log "Waiting for the 1Password CLI to be ready..."
for _ in $(seq 1 30); do op vault list >/dev/null 2>&1 && break; sleep 2; done

if PO_FW_TOKEN="$(op read "$PO_FW_REF" 2>/dev/null)" && [[ -n "$PO_FW_TOKEN" ]]; then
    printf '%s' "$PO_FW_TOKEN" | gh auth login --hostname github.com --with-token \
        && log "gh authenticated as po-fw from 1Password."
    unset PO_FW_TOKEN
else
    warn "Could not read the po-fw PAT from 1Password ($PO_FW_REF) — falling back to interactive login."
    gh auth status >/dev/null 2>&1 || gh auth login
fi
gh auth setup-git

# 6. Hand off to chezmoi (clones the private repo and applies everything)
log "Running chezmoi init --apply ${PRIVATE_REPO}..."
chezmoi init --apply "https://github.com/${PRIVATE_REPO}.git"

log "Done. Re-run skipped steps with:  chezmoi state delete-bucket --bucket=scriptState && chezmoi apply"
