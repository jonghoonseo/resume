# jonghoon-profile

서종훈(Skelter Labs CTO)의 프로필을 Claude가 알고 활용하게 하는 플러그인.

## 스킬

| 스킬 | 용도 |
| --- | --- |
| jonghoon-profile | Claude Docs 문서 "서종훈 프로필"을 읽고 갱신 |
| write-bio | 국문/영문 소개문·약력 (연사 소개, 보도자료, LinkedIn, 한 줄 소개) |
| proposal-staff-profile | 제안서·입찰용 투입 인력 프로필 표 (발주처 양식 또는 기본 양식) |
| resume-pdf | 프로필 문서로 Awesome-CV 스타일 이력서 PDF 생성 (국문·영문) |

## 데이터 원천

- Claude Docs 문서 "서종훈 프로필": https://claude.ai/artifact/XKoG4nCPpnr2Wt9EVVc3hC
- 이력 변경은 이 문서만 수정한다. 플러그인 재설치는 필요 없다.

## 개인정보

주민등록번호와 주소는 포함하지 않는다. 양식이 요구하면 빈칸으로 두고 직접 기입한다.

## 패키징·설치

```bash
cd plugin/jonghoon-profile
zip -r /tmp/jonghoon-profile.plugin . -x "*.DS_Store"
```

만든 `.plugin` 파일을 Claude에 올려 설치한다. 버전은 `.claude-plugin/plugin.json`의 `version`을 올린다.

## 저장소 안 다른 파일과의 관계

- `skills/resume-pdf/scripts/render_resume.py`는 `tools/resume_web/render_resume.py`와 같은 파일이다. 한쪽을 고치면 다른 쪽도 같이 고친다.
- 저장소 안에서 이력서를 만들 때는 `tools/resume_web/RULES.md`가 `resume-pdf` 스킬의 내용 규칙보다 우선한다.
