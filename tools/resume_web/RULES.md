# 이력서 작성 규칙

`site/data/resume_kor.json`(이력서 웹·PDF·챗봇의 데이터)을 Claude Docs "서종훈 프로필"로부터 만들거나 갱신할 때 따르는 규칙이다.
`bazel run //tools/resume_web:update_data`와 jonghoon-profile 플러그인의 resume-pdf 스킬이 이 파일을 기준으로 삼는다.

## 원칙

- 프로필 Doc에 있는 사실만 쓴다. 추정해서 채우지 않는다.
- 기존 JSON 갱신 시 구조와 섹션 순서를 유지하고 값만 Doc에 맞춘다.
- Doc을 읽을 수 없으면 파일을 바꾸지 않는다.

## 구조

- 섹션 순서: 경력 → 학력 → 보유 기술 → 프로젝트 → 자격증 → 연구 실적 → 강의·발표·수상.
- `person`: `name`, `name_html`(굵게 처리할 부분을 `<b>`로), `position`, `contacts`.
- `sections[]`: `title`, `type`(`entries` · `groups` · `skills` · `bullets`).
  - `entries`: `{title, org, date, bullets[]}`
  - `groups`: `{title, entries[]}`
  - `skills`: `{category, text, items[]}`
  - `bullets`: `items[]`
  - `bullets`·`items` 원소는 문자열이거나 `{label, text, items[]}`.
- 프로젝트는 회사별 그룹(스켈터랩스, LG전자, 연세대학교 연구 과제)으로 나누고 각 그룹 안은 최신순으로 정렬한다. `org`는 "발주사 · 역할" 형식이다.

## 내용

- **헤더 연락처**: 휴대폰, 회사 이메일, GitHub, LinkedIn.
- **경력**: 회사별 한 항목. 직위는 현재 직책만 쓰고 직책 변천 이력은 넣지 않는다.
- **보유 기술**: 과제명 나열이 아니라 기술·역량으로 쓴다. 항목마다 한두 줄로 요약하고, 세부 도구명은 대표적인 것만 남긴다. 생성형 AI 플랫폼·RAG·AI 보안은 현재 핵심 역량, 컴퓨터비전·증강현실은 이전 전문성으로 쓴다.
- **날짜**: `YYYY.MM`. 자격증 취득일만 `YYYY.MM.DD`.

## 넣지 않는 것

- 사내 직위 코드(L4~L8), 기술등급, 고용형태, 사번
- 주민등록번호, 주소
- 직책 변천 이력, 사내 조직명(CAO 등)
- 자격증 증빙 이미지와 자격번호
- 계약 중개사 같은 중간 경로 정보(예: "커니 경유")
- `(확인 필요)` 표시 값
