#!/usr/bin/env python3
"""Bump a self-contained formula and its bundled libraries to newer releases.

usage: update_formula.py [--write] FORMULA...

Versions, URLs and checksums come from homebrew-core, whose maintainers have
already reviewed them, or from the publisher where homebrew-core has no match.
Nothing is ever downgraded. Without --write, only reports. The last line of
output is a JSON list of the formulae that need a new bottle.
"""
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

FORMULA_DIR = Path(__file__).resolve().parent.parent / "Formula"
CORE_API = "https://formulae.brew.sh/api/formula/{}.json"
CORE_RUBY = "https://raw.githubusercontent.com/Homebrew/homebrew-core/HEAD/{}"

# Not part of the result, so a newer one alone is no reason to rebuild.
BUILD_TOOLS = {"cargo-c", "cargo-c-lock", "cmake-binary", "meson", "packaging", "rust-binary"}
CACHE = {}


def fetch(url):
    if url not in CACHE:
        request = urllib.request.Request(url, headers={"User-Agent": "homebrew-tap-updater"})
        if url.startswith("https://api.github.com/") and os.environ.get("GH_TOKEN"):
            request.add_header("Authorization", f"Bearer {os.environ['GH_TOKEN']}")
        for attempt in range(3):
            try:
                with urllib.request.urlopen(request, timeout=30) as response:
                    CACHE[url] = response.read().decode()
                break
            except OSError:
                if attempt == 2:
                    raise
    return CACHE[url]


def url_version(url):
    """The last dotted number in the file name, e.g. boost-1.92.0-b2-nodocs.tar.xz -> 1.92.0."""
    found = re.findall(r"\d+(?:\.\d+)+", url.rsplit("/", 1)[1])
    if not found:
        raise ValueError(f"no version in {url}")
    return found[-1]


def key(version):
    return tuple(int(part) for part in version.split("."))


def core(name):
    info = json.loads(fetch(CORE_API.format(name)))
    stable = info["urls"]["stable"]
    return stable["url"], stable["checksum"], info


def github_asset(repo, tag, pattern):
    release = json.loads(fetch(f"https://api.github.com/repos/{repo}/releases/tags/{tag}"))
    for asset in release["assets"]:
        if re.fullmatch(pattern, asset["name"]) and (asset.get("digest") or "").startswith("sha256:"):
            return asset["browser_download_url"], asset["digest"].removeprefix("sha256:")
    raise ValueError(f"{repo} {tag}: no asset {pattern} with a sha256")


def openssl_lts():
    # nmap bundles the 3.5 long-term series; do not jump to another one.
    refs = json.loads(fetch("https://api.github.com/repos/openssl/openssl/git/matching-refs/tags/openssl-3.5."))
    tags = [r["ref"].rsplit("/", 1)[1] for r in refs]
    newest = max((t for t in tags if re.fullmatch(r"openssl-3\.5\.\d+", t)), key=lambda t: key(t[8:]))
    return github_asset("openssl/openssl", newest, re.escape(newest) + r"\.tar\.gz")


def rust_binary():
    version = url_version(core("rust")[0])
    url = f"https://static.rust-lang.org/dist/rust-{version}-x86_64-apple-darwin.tar.xz"
    return url, fetch(url + ".sha256").split()[0]


def cmake_binary():
    version = url_version(core("cmake")[0])
    return github_asset("Kitware/CMake", f"v{version}", r"cmake-[\d.]+-macos-universal\.tar\.gz")


def cargo_c_lock():
    version = url_version(core("cargo-c")[0])
    return github_asset("lu-zero/cargo-c", f"v{version}", r"Cargo\.lock")


def packaging():
    files = json.loads(fetch("https://pypi.org/pypi/packaging/json"))["urls"]
    sdist = next(f for f in files if f["packagetype"] == "sdist")
    return sdist["url"], sdist["digests"]["sha256"]


def core_resource(formula, resource):
    ruby = fetch(CORE_RUBY.format(core(formula)[2]["ruby_source_path"]))
    found = re.search(rf'^\s*resource "{re.escape(resource)}" do\n\s*url "([^"]+)"\n(?:\s*mirror .*\n)*'
                      r'\s*sha256 "([0-9a-f]{64})"', ruby, re.M)
    if not found:
        raise ValueError(f"homebrew-core's {formula} has no resource {resource}")
    return found.groups()


SPECIAL = {
    ("nmap", "openssl"): openssl_lts,
    ("graphviz", "rust-binary"): rust_binary,
    ("graphviz", "cmake-binary"): cmake_binary,
    ("graphviz", "cargo-c-lock"): cargo_c_lock,
    ("graphviz", "packaging"): packaging,
    **{("git", name): (lambda name=name: core_resource("git", name))
       for name in ("Authen::SASL", "html", "man", "Net::SMTP::SSL")},
}


def version_in(url):
    # Cargo.lock's version is only in the release tag.
    return url_version(url.removesuffix("/Cargo.lock"))


def bump(block, indent, url, sha):
    """Return (new block, old version, new version), with the block unchanged if url is not newer."""
    old_url = re.search(rf'^{indent}url "([^"]+)"', block, re.M).group(1)
    old, new = version_in(old_url), version_in(url)
    if key(new) <= key(old):
        return block, old, old
    if not re.fullmatch(r"[0-9a-f]{64}", sha) or not re.fullmatch(r'https://[^\s"#\\]+', url):
        raise ValueError(f"unexpected url or checksum: {url} {sha}")
    block = block.replace(f'url "{old_url}"', f'url "{url}"', 1)
    mirror = ""
    if url.startswith("https://ftpmirror.gnu.org/"):
        path = url.removeprefix("https://ftpmirror.gnu.org/").removeprefix("gnu/")
        mirror = f'{indent}mirror "https://ftp.gnu.org/gnu/{path}"\n'
    block = re.sub(rf'(^{indent}url "[^"]+"\n)(?:{indent}mirror "[^"]+"\n)*{indent}sha256 "[0-9a-f]+"',
                   lambda m: f'{m.group(1)}{mirror}{indent}sha256 "{sha}"', block, count=1, flags=re.M)
    return block, old, new


def update(formula, write):
    path = FORMULA_DIR / f"{formula}.rb"
    text = path.read_text()
    changes, problems = [], []

    url, sha, _ = core(formula)
    head_end = re.search(r"^  (?:depends_on|livecheck|bottle)\b", text, re.M).start()
    head, old, new = bump(text[:head_end], "  ", url, sha)
    text = head + text[head_end:]
    main_changed = old != new
    if main_changed:
        changes.append(f"{formula} {old} -> {new}")

    rebuild = main_changed
    for match in list(re.finditer(r'^  resource "([^"]+)" do\n.*?^  end\n', text, re.M | re.S)):
        name, block = match.group(1), match.group(0)
        try:
            special = SPECIAL.get((formula, name))
            url, sha = special() if special else core(name)[:2]
            new_block, old, new = bump(block, "    ", url, sha)
        except (OSError, ValueError, KeyError, StopIteration) as error:
            problems.append(f"{formula}: could not check {name}: {error}")
            continue
        if name == "readline":
            # Its patch releases are separate patch files, which are listed by hand.
            patches = block.count("patch :p0 do")
            newest = key(core(name)[2]["versions"]["stable"])
            if newest > key(old) + (patches,):
                problems.append(f"{formula}: readline {core(name)[2]['versions']['stable']} needs a manual update")
            continue
        if old != new:
            text = text.replace(block, new_block, 1)
            changes.append(f"{name} {old} -> {new}")
            rebuild = rebuild or name not in BUILD_TOOLS

    if rebuild:
        # A new version starts without a revision; new libraries alone need the next one.
        revision = re.search(r"^  revision (\d+)\n", text, re.M)
        if main_changed:
            text = re.sub(r"^  revision \d+\n", "", text, count=1, flags=re.M)
        elif revision:
            text = text.replace(revision.group(0), f"  revision {int(revision.group(1)) + 1}\n", 1)
        else:
            text = re.sub(r"(^  license .*\n)", r"\1  revision 1\n", text, count=1, flags=re.M)
            if not re.search(r"^  revision 1$", text, re.M):
                raise ValueError(f"{formula}: no single-line license to put the revision after")
        text = re.sub(r"^  bottle do\n.*?^  end\n\n?", "", text, count=1, flags=re.M | re.S)
        if write:
            path.write_text(text)
    for change in changes:
        print(f"{formula}: {change}" + ("" if rebuild else " (build tool only, no rebuild)"))
    for problem in problems:
        print(f"::warning::{problem}")
    if not changes:
        print(f"{formula}: up to date")
    return rebuild


def main():
    args = sys.argv[1:]
    write = "--write" in args
    formulae = [a for a in args if a != "--write"]
    if not formulae:
        sys.exit(__doc__)
    print(json.dumps([f for f in formulae if update(f, write)]))


if __name__ == "__main__":
    main()
