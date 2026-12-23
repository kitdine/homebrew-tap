# homebrew-tap

Personal Homebrew tap for [AgentDeck](https://github.com/kitdine/agent-deck).

```bash
brew install kitdine/tap/agentdeck
agentdeck version
```

The formula installs the release binary only. Formula version and checksums
are updated manually per release.

## Weekly updates

`.github/workflows/update-formulae.yml` runs every Monday (and on demand). It
compares nmap, git, source-highlight, gnu-tar, gnupg, graphviz and the libraries
they bundle with homebrew-core, bumps what is outdated, and builds and tests the
Intel bottle. The new version reaches `main` only together with a working
bottle. A failed build leaves `main` as it was and GitHub reports the failure.
Bundled readline patches are only reported, not applied. AgentDeck is not included.

## nmap (self-contained, Intel macOS bottle)

```bash
brew install kitdine/tap/nmap
```

Same commands as homebrew-core's nmap (`nmap`, `ncat`, `nping`, `ndiff`), built
with Nmap's bundled libraries and a static OpenSSL, so it has no Homebrew
runtime dependency. Its Intel macOS bottle is built by
`.github/workflows/intel-bottle.yml` (run manually after bumping the version)
and published as a release asset. homebrew-core's `nmap` must be uninstalled
first, since both are named `nmap`.

## git (self-contained, Intel macOS bottle)

```bash
brew install kitdine/tap/git
```

Same files as homebrew-core's git, including `git-credential-osxkeychain`,
`git-credential-netrc`, `git-jump`, and the default `osxkeychain` helper, but
with pcre2 and gettext linked statically. Built by the same workflow as nmap.
homebrew-core's `git` must be uninstalled first, since both are named `git`.

## source-highlight (self-contained, Intel macOS bottle)

```bash
brew install kitdine/tap/source-highlight
```

Same files as homebrew-core's source-highlight, but with boost linked
statically. Built by the same workflow as nmap and git. homebrew-core's
`source-highlight` must be uninstalled first, since both have the same name.

## gnu-tar (Intel macOS bottle)

```bash
brew install kitdine/tap/gnu-tar
```

Same files as homebrew-core's gnu-tar (`gtar`), linked only to system libraries.
Built by the same workflow as nmap and git. homebrew-core's `gnu-tar` must be
uninstalled first, since both have the same name.

## gnupg (self-contained with pinentry, Intel macOS bottle)

```bash
brew install kitdine/tap/gnupg
```

Same files as homebrew-core's gnupg and pinentry, with every library linked
statically. Built by the same workflow as nmap and git. homebrew-core's `gnupg`
and `pinentry` must be uninstalled first. Library security fixes need a resource
bump in the formula and a rebuild.

## graphviz (self-contained, Intel macOS bottle)

```bash
brew install kitdine/tap/graphviz
```

Same commands, plugins and output formats as homebrew-core's graphviz. The
libraries its plugins load (cairo, pango, librsvg, gd and so on) are bundled in
the formula's own `libexec`. Built by the same workflow as nmap and git.
homebrew-core's `graphviz` must be uninstalled first, since both have the same
name. Library security fixes need a resource bump in the formula and a rebuild.
