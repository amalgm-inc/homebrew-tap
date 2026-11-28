# Amalgm Homebrew tap

```bash
brew install amalgm-inc/tap/amalgm
amalgm setup
```

Works on macOS and Linux. The formula installs the published npm package
[`amalgm`](https://www.npmjs.com/package/amalgm) with Node 24, pinned to one
exact build and its checksum. After setup, the runtime keeps itself up to date.

## Keeping the formula current

`.github/workflows/bump.yml` checks npm's `latest` tag every hour (or on a
`repository_dispatch` of type `amalgm-latest`, or by hand). When it moves, the
workflow pins the new build, installs and tests it on macOS and Linux, and
commits it only if both pass.

By hand:

```bash
scripts/bump.sh            # pin whatever `latest` is now
scripts/bump.sh 0.1.266    # pin one version
```

## Notes

- Homebrew normally makes npm skip packages published in the last day. Amalgm
  promotes builds within hours of publishing their `@amalgm` dependencies, so the
  formula drops that one flag. Every dependency is still pinned to an exact
  version and sha512 by the package's `npm-shrinkwrap.json`, and the package
  itself by the sha256 here.
- Install scripts run, because `better-sqlite3` and `node-pty` build native
  modules during install.
