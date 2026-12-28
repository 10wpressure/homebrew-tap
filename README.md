# Homebrew tap

Install [Adit](https://github.com/10wpressure/adit) on Apple Silicon macOS or x86-64 Linux.

```sh
brew install 10wpressure/tap/adit
adit --version
adit --demo
```

To upgrade, run `brew update` and `brew upgrade 10wpressure/tap/adit`.
The formula installs the CLI and terminal UI. Licenses, notices and
corresponding sources are in `$(brew --prefix adit)/share/adit`.

## Updating Adit

The [Adit workflow](https://github.com/10wpressure/homebrew-tap/actions/workflows/adit.yml)
checks for a new stable GitHub release every six hours. Use **Run workflow**
on `main` to check immediately. If scheduled runs have been disabled due
to inactivity, re-enable them in Actions.

An update requires a signed tag verified by GitHub and SHA256 digests
for both archives. Homebrew checks the downloads and runs a SQLite query
on both platforms before the workflow commits the formula. The update uses
the tap's own GitHub Actions token.
