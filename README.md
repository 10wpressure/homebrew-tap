# Homebrew tap

## Adit

Install [Adit](https://github.com/10wpressure/adit) on Apple Silicon macOS or x86-64 Linux.

```sh
brew install 10wpressure/tap/adit
adit --version
adit --demo
```

To upgrade, run `brew update` and `brew upgrade 10wpressure/tap/adit`.
The formula installs the CLI and terminal UI. Licenses, notices and
corresponding sources are in `$(brew --prefix adit)/share/adit`.

## cur

Install [cur](https://github.com/10wpressure/cur) on Apple Silicon macOS or x86-64 Linux.

```sh
brew install 10wpressure/tap/cur
cur --version
cur 100 usd btc
```

To upgrade, run `brew update` and `brew upgrade 10wpressure/tap/cur`.
The formula installs the CLI. The sample configuration, licenses and notices
are in `$(brew --prefix cur)/share/cur`.

## Updating the formulae

The [Adit workflow](https://github.com/10wpressure/homebrew-tap/actions/workflows/adit.yml)
and [cur workflow](https://github.com/10wpressure/homebrew-tap/actions/workflows/cur.yml)
check for new stable GitHub releases every six hours. Use **Run workflow**
on `main` to check immediately. If scheduled runs have been disabled due
to inactivity, re-enable them in Actions.

An update requires a signed tag verified by GitHub and SHA256 digests
for both archives. The tap commits the tested formula only if `main` still
points to the commit that started the run. Adit runs its Homebrew tests on
both platforms.

### cur release checks

The [cur release build](https://github.com/10wpressure/cur/blob/master/dev/package.sh)
builds and tests each archive on its native platform. The tap runs automated
`brew install` and `brew test` checks on Linux. Before updating the formula,
it verifies the checksums and required files in both new archives.

To check macOS-specific Homebrew behavior after changing the formula or
installer, select **Run workflow** and enable **full_test**. This runs both
platforms even when the formula is current. Without that option, manual and
scheduled runs skip installation when there is no new release.
