# 이력서 웹(site/)용 빌드 타깃.
#
#   bazel build //tools/resume_web:resume_pdf      site/data/resume_kor.json → PDF (bazel-bin)
#   bazel run   //tools/resume_web:sync_pdf        빌드한 PDF를 site/ 에 복사 (커밋 대상)
#   bazel run   //tools/resume_web:update_data     Claude Code 로 프로필 Doc → site/data/resume_kor.json 갱신
#
# PDF 렌더링은 weasyprint 를 쓰며, 로컬 uv 로 실행한다(비밀폐 local 액션).

exports_files(["render_resume.py"])

genrule(
    name = "resume_pdf",
    srcs = [
        "render_resume.py",
        "//:site/data/resume_kor.json",
    ],
    outs = ["resume_jonghoonseo_kor.pdf"],
    # weasyprint 는 pango(glib) 를 dlopen 한다. macOS Homebrew 경로는 기본 검색 경로가 아니라서 지정한다.
    cmd = " ".join([
        "DYLD_FALLBACK_LIBRARY_PATH=/opt/homebrew/lib:/usr/local/lib:$${DYLD_FALLBACK_LIBRARY_PATH:-}",
        "uv run --quiet --no-project --with weasyprint python3",
        "$(location render_resume.py)",
        "$(location //:site/data/resume_kor.json)",
        "$@",
    ]),
    tags = [
        "local",
        "no-remote",
        "no-sandbox",
    ],
)

sh_binary(
    name = "sync_pdf",
    srcs = ["sync_pdf.sh"],
    data = [":resume_pdf"],
    args = ["$(location :resume_pdf)"],
)

sh_binary(
    name = "update_data",
    srcs = ["update_data.sh"],
    tags = ["manual"],
)
