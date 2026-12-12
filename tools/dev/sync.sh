#!/usr/bin/env bash
# bazel run sync
# Claude Docs "서종훈 프로필" → site/data/resume_kor.json → site/resume_jonghoonseo_kor.pdf
# PDF 는 갱신된 JSON 으로 다시 빌드해야 하므로 두 단계를 각각 bazel run 으로 실행한다.
set -euo pipefail

cd "${BUILD_WORKSPACE_DIRECTORY:?bazel run 으로 실행하세요}"
bazel_bin="$(command -v bazel || echo tools/bazel)"

"$bazel_bin" run //tools/resume_web:update_data
"$bazel_bin" run //tools/resume_web:sync_pdf

echo
git status --short -- site/data/resume_kor.json site/resume_jonghoonseo_kor.pdf
echo "확인 후 커밋하고: bazel run deploy"
