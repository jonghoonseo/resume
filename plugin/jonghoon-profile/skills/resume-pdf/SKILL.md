---
name: resume-pdf
description: 서종훈(Skelter Labs CTO)의 이력서(Resume/CV)를 PDF로 생성한다. "이력서 PDF 만들어줘", "Resume 파일 생성", "CV 뽑아줘", "이력서 최신화", "영문 이력서 PDF" 같은 요청에 사용한다.
---

# 이력서 PDF 생성

Claude Docs 문서 **서종훈 프로필**의 최신 내용으로 Awesome-CV 스타일(빨간 강조색, 이름 중앙 헤더) PDF를 만든다.

## 규칙의 기준

resume 저장소(`github.com/jonghoonseo/resume`, 보통 `~/repos/resume`)에 접근할 수 있으면 `tools/resume_web/RULES.md`를 읽고 그 규칙을 따른다. 아래 "내용 규칙"은 저장소에 접근할 수 없을 때 쓰는 사본이며, 두 내용이 다르면 RULES.md가 우선한다.

저장소에서 작업할 때는 결과를 `site/data/resume_kor.json`(데이터)과 `site/resume_jonghoonseo_kor.pdf`(PDF)에 쓴다. PDF는 `bazel run //tools/resume_web:sync_pdf`로 만든다.

## 절차

1. jonghoon-profile 스킬의 방법대로 프로필 문서를 읽는다. 문서를 읽을 수 없으면 만들지 말고 사용자에게 알린다.
2. 언어를 정한다. 지정이 없으면 국문으로 만든다. 영문이면 직책·과제명·기술을 자연스러운 영문 이력서 표현으로 옮긴다.
3. `references/resume_kor.example.json`의 구조를 따라 이력서 JSON을 작성한다. 예시의 값은 참고만 하고, 모든 값은 방금 읽은 프로필 문서에서 다시 채운다.
4. 렌더링한다.
   ```bash
   pip install weasyprint   # 없을 때만 (pip 환경에 따라 --break-system-packages)
   python3 ${CLAUDE_PLUGIN_ROOT}/skills/resume-pdf/scripts/render_resume.py resume.json resume_jonghoonseo_kor.pdf
   ```
5. 페이지를 이미지로 변환해(`pdftoppm -r 60 -png`) 모든 페이지를 직접 보고 확인한다. 글자 깨짐, 빈 페이지, 잘린 항목이 없어야 한다.
6. PDF를 사용자에게 전달한다. 파일명은 `resume_jonghoonseo_kor.pdf`(영문은 `_eng`)로 한다.

## 내용 규칙

- 섹션 순서: 경력 → 학력 → 보유 기술 → 프로젝트 → 자격증 → 연구 실적 → 강의·발표·수상.
- 프로젝트는 회사별 그룹(스켈터랩스, LG전자, 연세대학교 연구 과제)으로 최신순 정렬한다. 소속(발주사)과 역할은 `org`에 "발주사 · 역할"로 쓴다.
- 보유 기술은 과제명 나열이 아니라 기술·역량으로 쓴다. 항목마다 한두 줄로 요약하고, 세부 도구명은 대표적인 것만 남긴다.
- 직책 변천(조직장·Head of Engineering 등 이력)은 이력서에 넣지 않는다. 경력 항목의 직위는 현재 직책(CTO)만 쓴다.
- 다음은 이력서에 넣지 않는다: 사내 직위 코드(L4~L8), 기술등급, 고용형태, 사번, 주민등록번호, 주소, 직책 변천 이력, 사내 조직명(CAO 등), 자격증 증빙 이미지·자격번호, 계약 중개 경로(예: "커니 경유"), `(확인 필요)` 표시 값.
- 연락처는 휴대폰, 회사 이메일, GitHub, LinkedIn을 헤더에 넣는다.
- 날짜는 `YYYY.MM` 형식으로 통일한다(자격증 취득일만 `YYYY.MM.DD`).
- 섹션 제목은 첫 단어 전체를 강조색(빨간색)으로 표시한다. 한 단어 제목(경력, 학력, 자격증 등)은 제목 전체가 빨간색이다.

## JSON 구조 요약

- `date`: 바닥글 왼쪽에 표시할 작성 시점 (예: `2026.12`)
- `person`: `name`, `name_html`(굵게 처리할 부분을 `<b>`로), `position`, `contacts`(문자열 배열)
- `sections[]`: `title`과 `type`
  - `entries`: `entries[]` = `{title, org, date, sub?, bullets[]}`
  - `groups`: `groups[]` = `{title, entries[]}`
  - `skills`: `skills[]` = `{category, text, items[]}`
  - `bullets`: `items[]`
- `bullets`·`items`의 원소는 문자열이거나 `{label, text, items[]}`이다.
