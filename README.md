# mac-bootstrap

Public one-line entry point for rebuilding a wiped Mac. It installs the
prerequisites, authenticates GitHub, and hands off to the private
`po-fw/workstation-setup` repo (chezmoi + 1Password), which does the rest.

## Run it

On a fresh macOS install, open **Terminal** and run:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/orma5/mac-bootstrap/main/bootstrap.sh)"
```

## Step 0 — before you run it

The script depends on 1Password, which depends on your **Secret Key** — and the
Secret Key is **not** on the wiped machine. So, first:

1. **Sign in to the 1Password desktop app.** Get your Secret Key from your
   Emergency Kit PDF or your phone's already-signed-in 1Password. Then enable:
   - Settings → Developer → **Integrate with 1Password CLI**
   - Settings → Developer → **Use the SSH agent**
2. **Connect the Footway VPN** (needed for the GitLab repo cloning step).
3. When `gh` prompts you to log in, authenticate as the account that can read
   the private repo (**po-fw**).

Everything else is automated by the private repo's chezmoi scripts. Anything not
ready (VPN, 1Password) is skipped with a warning and can be re-run later.
