<p align="center"><img src="docs/icon.png" alt="Codex Vista interlocking rings" width="100"></p>

# Codex Vista

Check remaining quotas and switch between Codex and Antigravity CLI accounts from the macOS menu bar. The interface stays in English regardless of your Mac’s language. Reset times use your local time zone.

[Download for Apple Silicon](https://github.com/shixl224/codex-vista/releases/latest) · [Build from source](#build-from-source) · [Acknowledgements](ACKNOWLEDGEMENTS.md) · [MIT license](LICENSE)

| Light mode | Dark mode |
| :---: | :---: |
| ![Light menu showing example quotas](docs/light.png) | ![Dark menu showing example quotas](docs/dark.png) |

The screenshots use fictional accounts and sample data.

## Install

The ZIP requires **macOS 14 or later on Apple Silicon**. This build uses an ad hoc signature and has no Apple notarization. macOS may block the downloaded app. You can also review the code and build it locally.

1. Download the ZIP and `SHA256SUMS.txt` from the same [release](https://github.com/shixl224/codex-vista/releases/latest). In the download directory, run `shasum -a 256 -c SHA256SUMS.txt`.
2. Quit any running copy of Vista, unzip the archive, and drag `Codex Vista.app` into Applications.
3. Open the app and click the **interlocking rings** in the menu bar.

### Requirements

- **Codex** uses the Codex CLI or a compatible desktop app that bundles it.
- **Antigravity** requires a CLI version that supports `login` and `usage --json`.
- **CodexBar** is optional. Vista uses provider icons from a local installation when available and falls back to macOS symbols.

## Using Vista

| Action | How it works |
| --- | --- |
| Check quotas | Bars show the percentage remaining in the 5-hour and 7-day windows when available. Right-click the panel to hide or show quotas. |
| Identify accounts | A blue highlight marks the active account for each service. Choose **Manage Accounts** and click the pencil to give an account a recognizable name. |
| Switch accounts | Select another account and confirm. Save your work first. Switching Codex accounts can close and reopen the desktop app and interrupt running tasks. Antigravity changes apply to new CLI sessions. |
| Preview existing accounts | If Codex Account Switcher is running, Vista opens in read-only mode. Click the eye icon to quit the original app and enable management after pending actions finish. |

### Local data and updates

Vista shares its account store and settings with Codex Account Switcher. Changes to saved accounts, including removals, affect both apps. Avoid managing the same accounts in both apps at once.

Vista saves account profiles, credentials, settings, and usage caches on your Mac. It contacts the relevant services to refresh account information. Keep authentication files and private account details out of screenshots and bug reports.

For updates, download a new build from [Releases](https://github.com/shixl224/codex-vista/releases). Vista does not install updates automatically.

## Build from source

Use Swift 6.2 or later and the macOS SDK from Xcode or the Command Line Tools. From the repository root, run the build and test scripts.

```sh
zsh scripts/vista-build.sh
zsh scripts/run-tests.sh
```

The build produces `dist/Codex Vista.app` for the architecture of the build machine.

## Credits

Thank you to [Zhao Liu](https://github.com/liuzhao1225) and the contributors to [Codex Account Switcher](https://github.com/liuzhao1225/codex-account-switcher). Their work on account switching, quota reporting, and the compact menu bar interface made Vista possible.

Vista is an independent macOS adaptation of [v0.2.7](https://github.com/liuzhao1225/codex-account-switcher/tree/v0.2.7). It preserves the upstream [MIT license](LICENSE). See the [acknowledgements](ACKNOWLEDGEMENTS.md) for project credits and a summary of changes.
