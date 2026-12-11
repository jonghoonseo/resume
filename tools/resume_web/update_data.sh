#!/usr/bin/env bash
# bazel run //tools/resume_web:update_data
# Claude Code(헤드리스)로 Claude Docs "서종훈 프로필"을 읽어 site/data/resume_kor.json 을 갱신한다.
#
# 필요 조건:
#   - claude CLI 로그인, Claude Docs 커넥터 사용 가능
#   - 작성 규칙: tools/resume_web/RULES.md
# 환경변수:
#   PROFILE_DOC_URL  프로필 Doc 주소 (기본값: 서종훈 프로필)
#   CLAUDE_FLAGS     claude 에 넘길 옵션 (기본값: 편집 자동 승인 + Claude Docs 읽기 도구 허용)
set -euo pipefail

cd "${BUILD_WORKSPACE_DIRECTORY:?bazel run 으로 실행하세요}"

doc_url="${PROFILE_DOC_URL:-https://claude.ai/artifact/XKoG4nCPpnr2Wt9EVVc3hC}"
docs_tools="Read,mcp__claude_ai_Claude_Docs__guide,mcp__claude_ai_Claude_Docs__read,mcp__claude_ai_Claude_Docs__query"
flags="${CLAUDE_FLAGS:---permission-mode acceptEdits --allowedTools ${docs_tools}}"
target="site/data/resume_kor.json"
before="$(shasum -a 256 "$target" 2>/dev/null | cut -d' ' -f1 || true)"

# shellcheck disable=SC2086
# --allowedTools 는 값을 여러 개 받으므로, 프롬프트 앞에 -- 를 둬 옵션 끝을 표시한다.
claude -p $flags -- "$(cat <<PROMPT
Claude Docs 문서 "서종훈 프로필"(${doc_url})을 Claude Docs 도구로 읽고, ${target} 를 갱신해.

- tools/resume_web/RULES.md 의 규칙을 그대로 따른다.
- ${target} 외의 파일은 수정하지 않는다. 끝나면 바뀐 항목만 한국어로 짧게 요약한다.
PROMPT
)"

python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$target"
after="$(shasum -a 256 "$target" | cut -d' ' -f1)"
if [[ "$before" == "$after" ]]; then
  echo "no change: ${target}"
else
  echo "updated: ${target}  → 다음: bazel run //tools/resume_web:sync_pdf"
fi
