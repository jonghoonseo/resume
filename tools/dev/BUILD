# 저장소 루트의 개발 명령 (//:edit, //:sync, //:local, //:deploy) 구현.
# 루트 BUILD 의 alias 로 실행한다: bazel run edit | sync | local | deploy

package(default_visibility = ["//:__pkg__"])

sh_binary(
    name = "edit",
    srcs = ["edit.sh"],
    tags = ["manual"],
)

sh_binary(
    name = "sync",
    srcs = ["sync.sh"],
    tags = ["manual"],
)

sh_binary(
    name = "local",
    srcs = ["local.sh"],
    tags = ["manual"],
)

sh_binary(
    name = "deploy",
    srcs = ["deploy.sh"],
    tags = ["manual"],
)
