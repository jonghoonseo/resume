#!/usr/bin/env bash
# Set up the local build environment for this repo.
#
# Downloads the Bazel version pinned in .bazelversion into .tools/, using the
# x86_64 build on macOS (runs via Rosetta on Apple Silicon).
#
# After running this, build the resume PDF with either:
#   bazel build //tools/resume_web:resume_pdf        # bazelisk picks up tools/bazel
#   .tools/bazel build //tools/resume_web:resume_pdf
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
        log "Installing Rosetta 2 (needed to run x86_64 Bazel)"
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

# PDF renderer (weasyprint) loads pango at runtime. Install it once on macOS.
if [[ "$os" == "Darwin" ]] && command -v brew >/dev/null; then
  if ! brew list pango >/dev/null 2>&1; then
    log "Installing pango (needed by the PDF renderer)"
    brew install pango
  fi
fi

if [[ "${1:-}" != "--no-build" ]]; then
  log "Building the resume PDF (needs uv; see tools/resume_web/README.md)"
  "$TOOLS_DIR/bazel" build //tools/resume_web:resume_pdf
  log "Done. PDF: bazel-bin/tools/resume_web/resume_jonghoonseo_kor.pdf"
fi
