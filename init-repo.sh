#!/usr/bin/env bash
# Set up the local build environment for this repo.
#
# The bazel-latex rules used here (see WORKSPACE) only ship TeX Live toolchains
# for x86_64-darwin / x86_64-linux and need a WORKSPACE-era Bazel. So we
# download the Bazel version pinned in .bazelversion into .tools/, using the
# x86_64 build on macOS (runs via Rosetta on Apple Silicon).
#
# After running this, build with either:
#   bazel build resume resume_kor        # bazelisk picks up tools/bazel
#   .tools/bazel build resume resume_kor
set -euo pipefail

cd "$(dirname "$0")"
ROOT="$PWD"
TOOLS_DIR="$ROOT/.tools"
BAZEL_VERSION="$(tr -d '[:space:]' < .bazelversion)"

log() { printf '==> %s\n' "$*"; }

os="$(uname -s)"
arch="$(uname -m)"
case "$os" in
  Darwin)
    platform="darwin-x86_64"
    if [[ "$arch" == "arm64" ]]; then
      if ! arch -x86_64 /usr/bin/true 2>/dev/null; then
        log "Installing Rosetta 2 (needed to run x86_64 Bazel/TeX Live)"
        softwareupdate --install-rosetta --agree-to-license
      fi
    fi
    ;;
  Linux)
    if [[ "$arch" != "x86_64" ]]; then
      echo "Unsupported Linux architecture: $arch (only x86_64 is supported)" >&2
      exit 1
    fi
    platform="linux-x86_64"
    ;;
  *)
    echo "Unsupported OS: $os" >&2
    exit 1
    ;;
esac

for cmd in curl git; do
  command -v "$cmd" >/dev/null || { echo "Missing required command: $cmd" >&2; exit 1; }
done

mkdir -p "$TOOLS_DIR"
bazel_bin="$TOOLS_DIR/bazel-$BAZEL_VERSION-$platform"
if [[ ! -x "$bazel_bin" ]]; then
  url="https://github.com/bazelbuild/bazel/releases/download/$BAZEL_VERSION/bazel-$BAZEL_VERSION-$platform"
  log "Downloading Bazel $BAZEL_VERSION ($platform)"
  curl -fSL --progress-bar -o "$bazel_bin.tmp" "$url"
  expected="$(curl -fsSL "$url.sha256" | awk '{print $1}')"
  if command -v shasum >/dev/null; then
    actual="$(shasum -a 256 "$bazel_bin.tmp" | awk '{print $1}')"
  else
    actual="$(sha256sum "$bazel_bin.tmp" | awk '{print $1}')"
  fi
  if [[ "$expected" != "$actual" ]]; then
    rm -f "$bazel_bin.tmp"
    echo "Checksum mismatch for Bazel download (expected $expected, got $actual)" >&2
    exit 1
  fi
  chmod +x "$bazel_bin.tmp"
  mv "$bazel_bin.tmp" "$bazel_bin"
fi
ln -sf "$(basename "$bazel_bin")" "$TOOLS_DIR/bazel"
log "Bazel ready: $("$TOOLS_DIR/bazel" --version)"

if [[ "${1:-}" != "--no-build" ]]; then
  log "Building resume and resume_kor (first run fetches TeX Live; takes a few minutes)"
  "$TOOLS_DIR/bazel" build resume resume_kor
  log "Done. PDFs: bazel-bin/resume.pdf, bazel-bin/resume_kor.pdf"
fi
