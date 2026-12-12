# tools/resume_web — 이력서 데이터·PDF 빌드

Claude Docs "서종훈 프로필"로 이력서 웹 데이터(`site/data/resume_kor.json`)와 PDF(`site/resume_jonghoonseo_kor.pdf`)를 만드는 Bazel 타깃.

## 갱신 절차

```bash
cd ~/repos/resume
bazel run //tools/resume_web:update_data   # 1. 프로필 Doc → site/data/resume_kor.json
git diff site/data/resume_kor.json         # 2. 변경 확인
bazel run //tools/resume_web:sync_pdf      # 3. JSON → PDF 렌더링 후 site/ 에 복사
git add site && git commit -m "이력서 갱신" && git push origin master   # 4. 배포
```

## 타깃

| 타깃 | 내용 |
| --- | --- |
| `:update_data` | Claude Code 헤드리스(`claude -p`)로 프로필 Doc을 읽어 JSON 갱신. 완료 후 JSON 유효성을 검사한다 |
| `:resume_pdf` | `site/data/resume_kor.json` → PDF (`bazel build`, 결과는 `bazel-bin`) |
| `:sync_pdf` | `:resume_pdf`를 빌드해 `site/resume_jonghoonseo_kor.pdf`로 복사 |

## 파일

| 파일 | 내용 |
| --- | --- |
| `RULES.md` | 이력서 작성 규칙 (포함·제외 항목, 구조, 표기). `update_data`와 jonghoon-profile 플러그인의 resume-pdf 스킬이 함께 따른다 |
| `render_resume.py` | JSON → HTML → PDF 렌더러 (Awesome-CV 스타일, weasyprint) |
| `update_data.sh`, `sync_pdf.sh` | `bazel run` 진입 스크립트 |

이력서에 무엇을 넣고 뺄지는 `RULES.md`만 고치면 된다.

## 사전 준비

- `uv` (PDF 렌더링 시 weasyprint를 임시 환경에 설치해 실행)
- macOS: `brew install pango` (weasyprint가 쓰는 시스템 라이브러리)
  - `cannot load library 'libgobject-2.0-0'` 에러가 나면 pango가 설치되지 않은 것이다.
- `claude` CLI 로그인, Claude Docs 커넥터 사용 가능 (`update_data`)

## 참고

- `update_data`는 끝날 때까지 출력이 없다. 보통 1~3분 걸린다.
- `update_data`가 쓰는 Claude 도구 권한은 스크립트 기본값으로 허용한다. 바꾸려면 `CLAUDE_FLAGS` 환경변수로 넘긴다.
- 다른 프로필 Doc을 쓰려면 `PROFILE_DOC_URL` 환경변수를 지정한다.
- `:resume_pdf`는 로컬 `uv`를 쓰는 비밀폐(local) 액션이다.
- 스크립트를 수정한 뒤 `... is not executable` 오류가 나면 `chmod +x tools/resume_web/*.sh`.
