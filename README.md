# homebrew-tap

Personal Homebrew tap for [AgentDeck](https://github.com/kitdine/agent-deck).

```bash
brew install kitdine/tap/agentdeck
agentdeck version
```

The formula installs the release binary only. Formula version and checksums
are updated manually per release.

## nmap (self-contained, Intel macOS bottle)

```bash
brew install kitdine/tap/nmap
```

Same commands as homebrew-core's nmap (`nmap`, `ncat`, `nping`, `ndiff`), built
with Nmap's bundled libraries and a static OpenSSL, so it has no Homebrew
runtime dependency. Its Intel macOS bottle is built by
`.github/workflows/nmap-bottle.yml` (run manually after bumping the version)
and published as a release asset. homebrew-core's `nmap` must be uninstalled
first, since both are named `nmap`.
