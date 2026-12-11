#!/usr/bin/env bash
# bazel run //tools/resume_web:sync_pdf
# 빌드된 이력서 PDF를 저장소의 site/ 로 복사한다 (GitHub Pages 배포 대상).
set -euo pipefail

src="$1"
dest="${BUILD_WORKSPACE_DIRECTORY:?bazel run 으로 실행하세요}/site/resume_jonghoonseo_kor.pdf"

cp -f "$src" "$dest"
chmod 644 "$dest"
echo "updated: site/resume_jonghoonseo_kor.pdf"
