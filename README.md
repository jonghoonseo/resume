# Jonghoon Seo's Resume

This repo contains a resume and CV for Jonghoon Seo.

## Layout

| Path | What |
| --- | --- |
| `site/` | Resume web page (GitHub Pages): browse, PDF download, chatbot UI |
| `tools/resume_web/` | Bazel targets: profile Doc -> `site/data/resume_kor.json` -> PDF |
| `worker/` | Chatbot backend (Cloudflare Python Worker) |
| `infra/terraform/` | Cloudflare and GitHub resources for deployment |
| `plugin/jonghoon-profile/` | Claude plugin: profile lookup, bios, proposal staff profiles, resume PDF |

Each directory has its own README with run instructions.

## Build

This repository is built using bazel. Set up the build environment once with:

```
$ ./init-repo.sh            # add --no-build to skip the initial build
```

It installs the Bazel version pinned in `.bazelversion` into `.tools/`.
Afterwards, `bazel` works via bazelisk (through `tools/bazel`):

```
$ bazel run //tools/resume_web:update_data   # profile Doc -> site/data/resume_kor.json
$ bazel run //tools/resume_web:sync_pdf      # JSON -> site/resume_jonghoonseo_kor.pdf
```
