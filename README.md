<p align="center">
  <img src="docs/icon.png" width="96" height="96" alt="">
</p>

<h1 align="center">Codex Vista</h1>

<p align="center">
  Switch accounts and check quotas for Codex and Antigravity CLI from the macOS menu bar.
</p>

<p align="center">
  <strong><a href="https://github.com/shixl224/codex-vista/releases/latest">Download for Apple Silicon</a></strong>
  &nbsp; · &nbsp;
  <a href="#build-from-source">Build from source</a>
  &nbsp; · &nbsp;
  <a href="https://github.com/shixl224/codex-vista/releases">Release notes</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/dark.png">
    <img src="docs/light.png" width="400" alt="Codex Vista menu with two sample Codex accounts and separate Gemini and Claude quotas for an Antigravity account">
  </picture>
</p>

## Installation

The prebuilt app requires **macOS 14 or later** on **Apple Silicon**.

1. Download the ZIP archive and `SHA256SUMS.txt` from the [latest release](https://github.com/shixl224/codex-vista/releases/latest).
2. In the folder containing both files, run `shasum -a 256 -c SHA256SUMS.txt`. Check that the result is `OK`.
3. Quit any running copy of Codex Vista. Unzip the archive and drag **Codex Vista.app** to **Applications**.

The release build is signed ad hoc and has not been notarized by Apple. If macOS prevents it from opening, you can [build from source](#build-from-source). Updates are manual.

## Getting started

### Add an account

Open **Codex Vista**, click the interlocking rings in the menu bar, and select **Manage Accounts**.

- Choose **Register Current Account** to save existing sign-ins on this Mac.
- To add another account, choose the corresponding action below and sign in through your browser.

| Service | Required software | Menu action |
| --- | --- | --- |
| Codex | Codex CLI or a version of Codex Desktop that bundles it | **Add Codex Account** |
| Antigravity | Antigravity CLI with support for `agy login` and `agy usage --json` | **Add Antigravity Account** |

Use the pencil beside an account to give it a label such as *Work* or *Personal*. The blue highlight identifies the active account for each service.

### Read the quota bars

Each bar shows the **percentage remaining** in a 5-hour or 7-day window, with reset times in your local time zone. Vista lists Gemini and Claude quotas separately when Antigravity reports both.

- In **Settings**, enable **Show Percentage in Menu Bar** and choose a window under **Status Bar Usage**. If the 5-hour window is unavailable, Vista uses the 7-day quota.
- Set **Low Usage Reminder** to get an alert when an active account’s remaining quota drops to or below your threshold.
- Right-click the menu and choose **Hide Quotas** for a compact account list. Choose **Show Quotas** to restore the bars.

### Switch accounts

**Finish any running Codex Desktop tasks before switching Codex accounts.** Vista closes and reopens Codex Desktop to apply the change. Switching Antigravity accounts only updates the CLI credential in macOS Keychain.

Select another account in the menu and confirm with **Switch Account**. Existing CLI sessions stay open. Start a new session to use the selected account.

## Local data and compatibility

Vista stores account profiles, credentials, settings, and cached usage data on your Mac. It contacts each provider to refresh account information. Keep authentication files and personal account details out of issue reports.

### Using Vista with Codex Account Switcher

Both apps share the same account store and settings. **Removing a saved profile in either app removes it from both.**

If Codex Account Switcher is running, Vista opens in read-only mode. Finish any pending actions in the original app, then click the eye icon in Vista and choose **Quit Original and Enable Management**.

## Build from source

Install Xcode or the Command Line Tools with **Swift 6.2 or later** and the macOS SDK. From the repository root, run the tests and build the app.

```sh
zsh scripts/run-tests.sh
zsh scripts/vista-build.sh
```

The build creates `dist/Codex Vista.app` for your Mac’s architecture.

## Acknowledgements and license

Codex Vista is an independent macOS adaptation of [Codex Account Switcher v0.2.7](https://github.com/liuzhao1225/codex-account-switcher/tree/v0.2.7). Thank you to [Zhao Liu](https://github.com/liuzhao1225) and the upstream contributors for the original menu bar design, account switching, and quota reporting.

Codex Vista is distributed under the [MIT License](LICENSE). See [Acknowledgements](ACKNOWLEDGEMENTS.md) for details on optional CodexBar icons and changes from upstream.
