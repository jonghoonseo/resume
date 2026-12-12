# tools/dev — 개발 명령

저장소 루트에서 `bazel run <명령>`으로 실행한다. 대상은 루트 `BUILD`의 alias다.

| 명령 | 하는 일 | 필요 |
| --- | --- | --- |
| `bazel run edit` | 프로필 원본(Claude Docs "서종훈 프로필")을 브라우저로 연다 | — |
| `bazel run sync` | 프로필 Doc → `site/data/resume_kor.json` → `site/resume_jonghoonseo_kor.pdf` | `claude` CLI 로그인, `uv` |
| `bazel run local` | 사이트 `http://localhost:8000` + 챗봇 Worker `http://localhost:8787` | `uv`, Node.js, `worker/.dev.vars` |
| `bazel run deploy` | `infra/terraform` apply 후 `master`를 origin에 push | `terraform`, Terraform 변수, push 권한 |

## 보통의 수정 흐름

```bash
bazel run edit      # Doc 수정
bazel run sync      # JSON·PDF 갱신
bazel run local     # 로컬 확인
git commit -am "이력서 갱신"
bazel run deploy    # Terraform 반영 + push → GitHub Actions 가 사이트·Worker 배포
```

## 명령별 참고

- **edit**: 다른 문서를 열려면 `PROFILE_DOC_URL`을 지정한다.
- **sync**: 내부에서 `//tools/resume_web:update_data`와 `//tools/resume_web:sync_pdf`를 차례로 실행한다. 작성 규칙은 `tools/resume_web/RULES.md`.
- **local**
  - `worker/.dev.vars`가 없으면 필요한 내용을 안내하고 멈춘다.
  - 실행할 때 `site/config.json`을 로컬 Worker 주소로 덮어쓴다. 이 파일은 저장소에 넣지 않는다.
  - 포트는 `SITE_PORT`, `WORKER_PORT`로 바꾼다.
  - 실제 Claude API를 호출하므로 질문마다 토큰 비용이 든다.
- **deploy**
  - `master`가 아니거나 커밋하지 않은 변경이 있으면 멈춘다(`DEPLOY_BRANCH`로 브랜치 변경).
  - `terraform apply`는 변경 내용을 보여 주고 `yes` 입력을 기다린다. 변경이 없으면 그대로 push 단계로 넘어간다.
  - push 후 `site/`, `worker/`에 바뀐 것이 있으면 각각 `pages`, `worker` 워크플로가 실행된다.
