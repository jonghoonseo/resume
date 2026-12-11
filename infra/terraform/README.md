# 이력서 웹 + 챗봇 인프라

이력서 웹(GitHub Pages)과 이력서 챗봇(Cloudflare Worker)의 배포 리소스를 Terraform으로 관리한다.

## 구성

```
브라우저 ── GitHub Pages (site/)          이력서 화면, PDF 다운로드, 채팅 창
   │
   └── POST /chat ── Cloudflare Python Worker (worker/src/entry.py)
                        ├─ Turnstile 토큰 검증
                        ├─ /session: 이름·이메일·동의 + Turnstile → 세션 발급 (D1 visitors)
                        ├─ /chat: 세션 확인 → 답변 → 질문·답변 저장 (D1 messages)
                        ├─ 매일 cron: 보유기간(365일) 지난 이용자·대화 파기
                        ├─ IP 단위 레이트리밋 (분당 6회 기본)
                        ├─ site/data/resume_kor.json 을 프로필로 로드 (10분 캐시)
                        └─ Claude API (claude-haiku-5-5, 프로필은 prompt caching)
```

| 리소스 | 역할 |
| --- | --- |
| `cloudflare_turnstile_widget.resume_chat` | 채팅 요청의 봇 차단. 사이트 키는 Pages, 시크릿은 Worker로 전달 |
| `cloudflare_d1_database.resume_chat` | 챗봇 이용자(이름·이메일·동의 시각)와 대화 기록. `prevent_destroy` 로 보호 |
| `github_repository_pages.resume` | Pages를 워크플로 배포(`.github/workflows/pages.yml`) 방식으로 설정 |
| `github_actions_variable.*` | Pages 워크플로가 `site/config.json`에 넣을 Worker 주소·Turnstile 사이트 키, Worker 워크플로가 쓸 Cloudflare 계정 ID |
| `github_actions_secret.*` | Worker 워크플로가 쓸 Cloudflare 배포 토큰, Anthropic 키, Turnstile 시크릿 |

Worker 자체는 Terraform 리소스가 아니다. Python Workers는 배포 시점에 메모리 스냅샷을 만들어야 해서 `pywrangler deploy`로 배포한다(`.github/workflows/worker.yml`). Worker 설정(변수, 레이트리밋, workers.dev 공개)은 `worker/wrangler.toml`에서 관리한다.

비용: GitHub Pages, Cloudflare Workers Free(일 100,000 요청), Turnstile은 무료다. 비용은 Claude API 토큰 사용량만 발생한다. Anthropic 콘솔에서 월 지출 한도를 설정한다.

## 사전 준비

1. Cloudflare 계정, 계정 ID, workers.dev 서브도메인 (대시보드 Workers & Pages에서 확인, 처음이면 한 번 생성)
2. Cloudflare API 토큰 (Account 권한): `D1:Edit`, `Turnstile:Edit`, `Workers Scripts:Edit`
3. GitHub 토큰: fine-grained PAT 라면 이 저장소에 `Pages`, `Variables`, `Secrets` Read and write (`gh auth token` 도 가능)
4. Anthropic API 키
5. 저장소에 `.github/workflows/pages.yml`, `.github/workflows/worker.yml`

## 배포

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars   # 계정 ID, workers.dev 서브도메인 입력

export TF_VAR_cloudflare_api_token=...
export TF_VAR_anthropic_api_key=...
export GITHUB_TOKEN=$(gh auth token)

terraform init
terraform plan
terraform apply
```

apply 후 whois.co.kr DNS 에 `terraform output pages_dns_record` 의 CNAME(`resume.jseo.kr` → `jonghoonseo.github.io`)을 등록한다. 인증서가 발급되면 저장소 Settings → Pages 에서 Enforce HTTPS 를 켠다.

apply 후 Actions에서 `worker` 워크플로와 `pages` 워크플로를 한 번씩 수동 실행한다. 이후에는 `master`에 `worker/`, `site/` 변경을 push 하면 각각 배포된다.

## 개인정보 처리

- 수집 항목: 이름, 이메일, 대화 내용 / 목적: 문의 응대 및 연락 / 보유기간: 수집일로부터 1년
- 고지 문구는 `site/index.html`의 동의 영역, 보유기간 값은 `worker/wrangler.toml`의 `RETENTION_DAYS`에 있다. 바꿀 때는 둘을 함께 바꾼다.
- 파기: Worker의 cron(매일 03:00 KST)이 보유기간이 지난 이용자와 대화를 삭제한다.
- 개별 삭제 요청: `uv run pywrangler d1 execute resume-chat --remote --command "DELETE FROM messages WHERE session_id IN (SELECT id FROM visitors WHERE email='...'); DELETE FROM visitors WHERE email='...';"`

## 대화 기록 조회

Cloudflare 대시보드 → Storage & Databases → D1 → `resume-chat` → Console, 또는:

```bash
cd worker
uv run pywrangler d1 execute resume-chat --remote --command \
  "SELECT v.name, v.email, m.role, m.content, m.created_at
     FROM messages m JOIN visitors v ON v.id = m.session_id
    ORDER BY m.id DESC LIMIT 50"
```

## 운영

- **이력서 내용 갱신**: 프로필 Doc 수정 후 아래를 실행하고 `site/` 변경을 push 한다. Worker는 10분 안에 새 프로필을 읽는다.
  ```bash
  bazel run //tools/resume_web:update_data   # 프로필 Doc → site/data/resume_kor.json (Claude Code 헤드리스)
  bazel run //tools/resume_web:sync_pdf      # JSON → PDF 렌더링 후 site/ 에 복사
  ```
- **Worker 코드·설정 변경**: `worker/src/entry.py` 또는 `worker/wrangler.toml`을 고쳐 push 한다. 레이트리밋은 `[[ratelimits]]`, 모델은 `[vars] MODEL`.
- **로컬 실행**: `cd worker && uv run pywrangler dev` (TURNSTILE_SECRET 미설정 시 봇 확인을 건너뜀).
- **키 교체**: `anthropic_api_key` 변수를 바꿔 `terraform apply` 후 `worker` 워크플로를 다시 실행한다.
- **로그 확인**: Cloudflare 대시보드 → Workers → `resume-chat` → Logs (observability 활성화).
- **상태 파일**: `terraform.tfstate`에는 시크릿이 들어가므로 커밋하지 않는다. 여러 장소에서 관리하려면 원격 백엔드를 추가한다.
