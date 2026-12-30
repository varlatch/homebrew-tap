# Varlatch Homebrew tap

Homebrew formula and cask for [Varlatch](https://varlatch.com), the self-host-first
secrets and configuration manager.

| Name | What it installs |
| --- | --- |
| `varlatch` (formula) | The `varlatch` CLI, one native binary for your Mac or Linux machine |
| `varlatch-menubar` (cask) | [Varlatch for macOS](https://github.com/varlatch/macos-menubar), your sessions in the menu bar, with the CLI |

## Install

The menu bar app, with the CLI:

```bash
brew trust varlatch/tap
brew install --cask varlatch/tap/varlatch-menubar
open /Applications/Varlatch.app
```

Homebrew loads formulae and casks from a tap like this one only once you
trust it. The app is the one from its
[release page](https://github.com/varlatch/macos-menubar/releases), signed
with Apple Developer ID and notarized by Apple. Needs macOS 13 or newer.

Only the CLI:

```bash
brew install varlatch/tap/varlatch
varlatch --version
```

The CLI is the release's native binary for your platform (macOS or Linux,
Apple Silicon or Intel); it needs no Node.js.

Then sign in to your server:

```bash
varlatch login --server https://varlatch.example.com
```

## Upgrade

```bash
brew update
brew upgrade varlatch varlatch-menubar
```

Homebrew quits a running app and opens the new version.

### The app from 0.5.0 or older

Until 0.5.0 the app was a formula that Homebrew compiled on your Mac. It is a
cask now. If you trust the whole tap, `brew update` installs the cask for you;
otherwise it tells you to do it yourself. Either way, finish with:

```bash
brew trust varlatch/tap
brew install --cask varlatch/tap/varlatch-menubar
open /Applications/Varlatch.app
brew uninstall --formula varlatch-menubar
```

Opening the new app once makes it take over: it quits the old copy, removes
the old link in `~/Applications` and the old LaunchAgent, and keeps your
settings and sign-ins.

Homebrew owns the installed files, so a Homebrew CLI refuses
`varlatch self-update` and points you to `brew upgrade varlatch` instead.

## Uninstall

Turn off **Open at login** in the app's Settings first, quit it, then:

```bash
brew uninstall --cask varlatch-menubar
brew uninstall varlatch
brew untap varlatch/tap
```

Uninstalling leaves your sign-ins in `~/.config/varlatch/`. Run
`varlatch logout --server <url>` first to revoke a credential on its
server, or delete that directory to forget them locally.

## Maintaining the tap

### A new Varlatch release

[`bump-varlatch.yml`](.github/workflows/bump-varlatch.yml) looks for a new
[varlatch/varlatch](https://github.com/varlatch/varlatch/releases) release every
six hours. It checks the release's signature and hash, opens a pull request
that bumps `Formula/varlatch.rb`, and merges it once CI passes.

- **To skip a release,** close its pull request. It is not opened again, and
  the next release gets its own.
- **When CI fails or something else blocks the merge,** the pull request stays
  open and the scheduled run fails until a newer release replaces it or someone deals with it.
- **After 60 days without a commit,** GitHub turns off scheduled workflows in a
  public repository. Turn it back on in the Actions tab; releases normally
  keep this from happening.

To bump by hand, or to redo what the workflow does, for version `X.Y.Z`:

1. Download the release's CLI binaries for macOS and Linux, its checksums,
   and its signature into an empty directory:

   ```bash
   gh release download vX.Y.Z --repo varlatch/varlatch \
     --pattern 'varlatch-X.Y.Z-darwin-*' --pattern 'varlatch-X.Y.Z-linux-*' \
     --pattern 'SHA256SUMS' --pattern 'SHA256SUMS.sigstore.json'
   ```

2. Check the signature on `SHA256SUMS` (needs `cosign`), then the files
   against it:

   ```bash
   cosign verify-blob SHA256SUMS --bundle SHA256SUMS.sigstore.json \
     --certificate-identity "https://github.com/varlatch/varlatch/.github/workflows/release.yml@refs/tags/vX.Y.Z" \
     --certificate-oidc-issuer https://token.actions.githubusercontent.com
   grep -E ' varlatch-X\.Y\.Z-(darwin|linux)-(amd64|arm64)$' SHA256SUMS
   shasum -a 256 varlatch-X.Y.Z-darwin-* varlatch-X.Y.Z-linux-*
   ```

   Each binary's hash must match its line.

3. On a branch, set each of the four `url` lines to the new version, and
   the `sha256` after each to that binary's hash.

4. Check it locally, with this checkout as the tap:

   ```bash
   brew style varlatch/tap
   brew audit --strict --online varlatch/tap/varlatch
   brew reinstall --build-from-source varlatch/tap/varlatch
   brew test varlatch/tap/varlatch
   ```

5. Open a pull request and start CI on its branch, because a change to this
   formula alone doesn't start it: `gh workflow run ci.yml --ref <branch>`. It
   runs the same checks on a macOS runner; merge once it passes.

### A new release of the menu bar app

Once the release workflow of
[varlatch/macos-menubar](https://github.com/varlatch/macos-menubar/releases)
has published `vX.Y.Z` and its last job has passed:

1. Take the disk image's hash from the release:

   ```bash
   curl -fsSL https://github.com/varlatch/macos-menubar/releases/download/vX.Y.Z/SHA256SUMS
   ```

2. On a branch, set `version` and `sha256` in `Casks/varlatch-menubar.rb`.

3. Check it with this checkout as the tap
   (`brew audit --strict --online --cask varlatch/tap/varlatch-menubar`),
   open a pull request, and merge once CI passes. CI also checks Apple's
   signature, our Team ID and the notarization of the installed app.

[`tap_migrations.json`](tap_migrations.json) is what moves people from the old
formula to the cask. Keep it.

### Working on a checkout

`brew tap` clones the tap, so to try changes before they are pushed, put a
link to your checkout in its place:

```bash
tap="$(brew --repository)/Library/Taps/varlatch/homebrew-tap"
rm -rf "$tap" && mkdir -p "$(dirname "$tap")" && ln -s "$PWD" "$tap"
brew trust varlatch/tap
```

To go back to the published tap, remove the link (`rm "$tap"`) and run
`brew tap varlatch/tap`.

## License

Copyright © 2026 Robotsson. Licensed under the Apache License 2.0; see
[`LICENSE`](LICENSE).
