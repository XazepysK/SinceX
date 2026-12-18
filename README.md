# SinceX

Binary-only releases.

## Install

Windows (PowerShell):
```powershell
irm https://raw.githubusercontent.com/XazepysK/SinceX/main/install.ps1 | iex
```

Linux / Termux / Android (sh):
```sh
curl -fsSL https://raw.githubusercontent.com/XazepysK/SinceX/main/install.sh | sh
```

## Setup

Installer:
- detects OS + arch
- downloads matching raw binary from GitHub Release tag `bin`
- asks permission before install
- installs to PATH (`~/.local/bin`, Termux `$PREFIX/bin`, Windows `%USERPROFILE%\.sincex\bin`)
- asks to run `sx setup` for dependency install/check (permission-gated)

Manual setup:
```sh
sx setup
# non-interactive:
sx setup --yes
```

No zip/tar dependency.

## Release assets
- Tag: `bin`
- Assets: `sincex-<os>-<arch>[.exe]` (raw binaries) + `sincex-*.vsix`

## Usage
```sh
sx --help
sx run file.sx
sx build file.sx -o app
```
