#!/usr/bin/env bash
# bazel run edit
# 프로필 원본인 Claude Docs "서종훈 프로필"을 브라우저로 연다.
set -euo pipefail

doc_url="${PROFILE_DOC_URL:-https://claude.ai/artifact/XKoG4nCPpnr2Wt9EVVc3hC}"

if command -v open >/dev/null; then
  open "$doc_url"
elif command -v xdg-open >/dev/null; then
  xdg-open "$doc_url"
else
  echo "$doc_url"
  exit 0
fi
echo "opened: $doc_url"
echo "수정 후: bazel run sync"
