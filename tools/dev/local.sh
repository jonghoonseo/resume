#!/usr/bin/env bash
# bazel run local
# 사이트(http://localhost:8000)와 챗봇 Worker(http://localhost:8787)를 로컬에서 함께 실행한다.
# Ctrl+C 로 둘 다 종료한다.
#
# 필요: uv, Node.js, worker/.dev.vars (ANTHROPIC_API_KEY 등, worker/README.md 참고)
set -euo pipefail

cd "${BUILD_WORKSPACE_DIRECTORY:?bazel run 으로 실행하세요}"
site_port="${SITE_PORT:-8000}"
worker_port="${WORKER_PORT:-8787}"

if [[ ! -f worker/.dev.vars ]]; then
  cat >&2 <<MSG
worker/.dev.vars 가 없습니다. 다음 내용으로 만든 뒤 다시 실행하세요:

ANTHROPIC_API_KEY=sk-ant-...
PROFILE_URL=http://localhost:${site_port}/data/resume_kor.json
ALLOWED_ORIGINS=http://localhost:${site_port}
MSG
  exit 1
fi

# 로컬용 챗봇 접속 정보 (site/config.json 은 저장소에 넣지 않는 파일)
printf '{"chatApiUrl":"http://localhost:%s","turnstileSiteKey":""}\n' "$worker_port" > site/config.json

site_log="${TMPDIR:-/tmp}/resume-site.log"
python3 -m http.server "$site_port" --bind 127.0.0.1 --directory site >"$site_log" 2>&1 &
site_pid=$!
trap 'kill "$site_pid" 2>/dev/null || true' EXIT

# 사이트 서버가 실제로 떴는지 확인한다 (포트 충돌 등으로 바로 죽는 경우를 드러낸다).
for _ in 1 2 3 4 5 6 7 8 9 10; do
  curl -fsS -o /dev/null "http://127.0.0.1:${site_port}/" 2>/dev/null && break
  if ! kill -0 "$site_pid" 2>/dev/null; then
    echo "사이트 서버가 시작되지 않았습니다 (${site_log}):" >&2
    cat "$site_log" >&2
    exit 1
  fi
  sleep 0.5
done

cd worker
uv run pywrangler d1 migrations apply resume-chat --local
echo "site:   http://localhost:${site_port}"
echo "worker: http://localhost:${worker_port}"
uv run pywrangler dev --port "$worker_port"
