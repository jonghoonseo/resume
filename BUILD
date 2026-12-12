# 이력서 웹 데이터 (//tools/resume_web 이 PDF 렌더링에 사용)
exports_files(["site/data/resume_kor.json"])

# 개발 명령 (구현: //tools/dev)
#   bazel run edit     프로필 Claude Doc 열기
#   bazel run sync     프로필 Doc → site/data/resume_kor.json → PDF
#   bazel run local    사이트(:8000) + 챗봇 Worker(:8787) 로컬 실행
#   bazel run deploy   terraform apply + git push origin master
alias(
    name = "edit",
    actual = "//tools/dev:edit",
)

alias(
    name = "sync",
    actual = "//tools/dev:sync",
)

alias(
    name = "local",
    actual = "//tools/dev:local",
)

alias(
    name = "deploy",
    actual = "//tools/dev:deploy",
)
