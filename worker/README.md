# worker — 이력서 챗봇 백엔드

Cloudflare Python Worker. 사이트(`site/`)의 챗봇 요청을 받아 Claude API로 답하고, 이용자 정보와 대화를 D1에 저장한다.

## API

| 경로 | 내용 |
| --- | --- |
| `POST /session` | 이름·이메일·개인정보 동의 + Turnstile 확인 후 세션 발급 |
| `POST /chat` | 세션 확인 → 답변 생성 → 질문·답변 저장 |
| `GET /health` | 상태 확인 |
| cron (매일 03:00 KST) | 보유기간(`RETENTION_DAYS`)이 지난 이용자·대화 파기 |

보호 장치: 허용 Origin 검사, IP당 분당 6회 레이트리밋, 입력 1,000자·답변 1,500토큰 제한(넘으면 잘렸다는 안내를 붙임). 답변 근거는 `PROFILE_URL`의 이력서 JSON뿐이다.

## 구성

| 파일 | 내용 |
| --- | --- |
| `src/entry.py` | Worker 코드 |
| `wrangler.toml` | 변수, D1, 레이트리밋, cron 설정 |
| `migrations/` | D1 스키마 (visitors, messages) |
| `pyproject.toml` | Python 프로젝트 설정 (런타임 의존성 없음, 개발 도구 `workers-py`) |
| `.dev.vars` | 로컬 실행용 시크릿. 저장소에 넣지 않는다 |

## 로컬 실행

필요: `uv`, Node.js

```bash
cd worker

cat > .dev.vars <<'EOF'
ANTHROPIC_API_KEY=sk-ant-...
PROFILE_URL=http://localhost:8000/data/resume_kor.json
ALLOWED_ORIGINS=http://localhost:8000
EOF

uv run pywrangler d1 migrations apply resume-chat --local   # 최초 1회
uv run pywrangler dev                                        # http://localhost:8787
```

- `TURNSTILE_SECRET`이 없으면 봇 확인을 건너뛴다.
- 이력서 JSON을 읽으려면 `site/`를 `8000` 포트로 함께 띄운다.
- 실제 Claude API를 호출하므로 토큰 비용이 든다.

### 확인

```bash
curl http://localhost:8787/health

curl -s -X POST http://localhost:8787/session \
  -H "Origin: http://localhost:8000" -H "Content-Type: application/json" \
  -d '{"name":"테스트","email":"test@example.com","consent":true}'

curl -s -X POST http://localhost:8787/chat \
  -H "Origin: http://localhost:8000" -H "Content-Type: application/json" \
  -d '{"sessionId":"<sessionId>","message":"RAG 경험 알려줘"}'

curl "http://localhost:8787/cdn-cgi/local/scheduled"   # 파기 cron 1회 실행
```

- 프로필은 10분간 캐시한다. 이력서 JSON을 바꾼 뒤 바로 반영하려면 `pywrangler dev`를 다시 시작한다.

### 저장된 대화 보기

```bash
uv run pywrangler d1 execute resume-chat --local --command \
  "SELECT v.name, v.email, m.role, m.content, m.created_at
     FROM messages m JOIN visitors v ON v.id = m.session_id ORDER BY m.id"
```

운영 DB는 `--local` 대신 `--remote`를 쓴다.

## 배포

`master`에 `worker/` 변경을 push 하면 `.github/workflows/worker.yml`이 D1 마이그레이션 적용 → `pywrangler deploy` → 시크릿 등록을 실행한다. 시크릿과 D1 ID는 `infra/terraform`이 GitHub에 등록한다.

설정 변경:

- 모델: `wrangler.toml`의 `[vars] MODEL`
- 레이트리밋: `[[ratelimits]]`
- 보유기간: `RETENTION_DAYS` (사이트의 개인정보 안내 문구와 함께 변경)
