# mac-bootstrap

Public one-line entry point for rebuilding a wiped Mac. It installs the
prerequisites, authenticates GitHub, and hands off to the private
`po-fw/workstation-setup` repo (chezmoi + 1Password), which does the rest.

## Run it

On a fresh macOS install, open **Terminal** and run:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/orma5/mac-bootstrap/main/bootstrap.sh)"
```

## Before you start

Have your 1Password **Secret Key** to hand — it is **not** on a wiped machine.
Get it from your Emergency Kit PDF or your phone's already-signed-in 1Password.

The script installs the 1Password app for you and then **pauses** so you can set
it up. You don't need to do anything in 1Password before running.

## What you'll be asked during the run

1. **1Password pause** — when the script pauses, in the desktop app:
   - **Sign in** with your Secret Key, then enable
     Settings → Developer → **Integrate with 1Password CLI** and **Use the SSH agent**.
     (First-time SSH-agent setup: **decline** its offer to edit `~/.ssh/config` and
     don't import keys — this setup manages SSH config itself.)
   - Press **Enter** to continue.
2. **GitHub** then authenticates automatically from your **po-fw** token in
   1Password — you're only prompted to log in if that token can't be read.
3. **Footway VPN** — later in the run the script downloads the profile and opens
   OpenVPN Connect's import dialog; **confirm the import, connect, and press Enter**.

Everything else is automated by the private repo's chezmoi scripts. Anything not
ready (VPN, 1Password) is skipped with a warning and can be re-run later.
