# site — 이력서 웹

GitHub Pages로 배포하는 이력서 화면. 이력서 보기, PDF 다운로드, 이력서 챗봇(Ask about Jonghoon Seo)을 제공한다.

## 구성

| 파일 | 내용 |
| --- | --- |
| `index.html`, `style.css`, `app.js` | 화면, 스타일, 이력서 렌더링·챗봇 클라이언트 |
| `data/resume_kor.json` | 이력서 데이터. 화면, PDF, 챗봇이 모두 이 파일을 쓴다 |
| `resume_jonghoonseo_kor.pdf` | 다운로드용 PDF (`bazel run //tools/resume_web:sync_pdf`로 생성) |
| `config.json` | 챗봇 접속 정보. 배포 시 워크플로가 생성하며 저장소에는 넣지 않는다 |

## 로컬 실행

```bash
cd site
echo '{"chatApiUrl":"http://localhost:8787","turnstileSiteKey":""}' > config.json
python3 -m http.server 8000
```

브라우저에서 `http://localhost:8000`을 연다. 챗봇까지 쓰려면 `worker/`를 함께 실행한다(`worker/README.md`).

- 수정한 내용이 안 보이면 강력 새로고침(Cmd+Shift+R)한다.
- 다른 PC에서 확인할 때: `ssh -N -L 8000:localhost:8000 -L 8787:localhost:8787 office` 후 그 PC에서 `http://localhost:8000`.

## 이력서 내용 갱신

```bash
bazel run //tools/resume_web:update_data   # 프로필 Doc → data/resume_kor.json
bazel run //tools/resume_web:sync_pdf      # JSON → PDF
```

자세한 내용은 `tools/resume_web/README.md`.

## 배포

`master`에 `site/` 변경을 push 하면 `.github/workflows/pages.yml`이 GitHub Pages에 배포한다. 배포 직후에는 Pages 캐시 때문에 최대 10분 정도 이전 내용이 보일 수 있다.

주소: `https://resume.jseo.kr/`

## 개인정보 고지

챗봇 시작 화면의 개인정보 수집·이용 안내는 `index.html`의 `#chat-gate`에 있다. 보유기간을 바꿀 때는 `worker/wrangler.toml`의 `RETENTION_DAYS`도 함께 바꾼다.
