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
#  STEP 0 — do this BEFORE running the script:
#    1. Sign in to the 1Password DESKTOP app. You need your Secret Key, which
#       is NOT on this wiped machine — get it from your Emergency Kit or your
#       phone's already-signed-in 1Password. Then enable:
#         Settings > Developer > "Integrate with 1Password CLI"  = ENABLED
#         Settings > Developer > "Use the SSH agent"             = ENABLED
#    2. Connect the Footway VPN (needed for GitLab repo cloning).
#  When gh asks you to log in below, authenticate as the account that can read
#  the private repo (po-fw).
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

# 3. Bootstrap tools
log "Installing chezmoi, gh, 1password-cli..."
brew install chezmoi gh 1password-cli

# 4. Authenticate GitHub (private repo) so git can clone over HTTPS
if ! gh auth status >/dev/null 2>&1; then
    log "Log in to GitHub as the account with access to ${PRIVATE_REPO} (po-fw)..."
    gh auth login
fi
gh auth setup-git

cat <<'MANUAL'

------------------------------------------------------------------
Before continuing, make sure:
  1. The 1Password desktop app is open and signed in, with
     Settings > Developer > "Integrate with 1Password CLI"  = ENABLED
     Settings > Developer > "Use the SSH agent"             = ENABLED
  2. You are connected to the Footway VPN (for GitLab repo cloning).
Anything not ready yet will be skipped with a warning and can be re-run later.
------------------------------------------------------------------

MANUAL

# 5. Hand off to chezmoi (clones the private repo and applies everything)
log "Running chezmoi init --apply ${PRIVATE_REPO}..."
chezmoi init --apply "https://github.com/${PRIVATE_REPO}.git"

log "Done. Re-run skipped steps with:  chezmoi state delete-bucket --bucket=scriptState && chezmoi apply"
