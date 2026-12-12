# Jonghoon Seo's Resume

This repo contains a resume and CV for Jonghoon Seo.

## Layout

| Path | What |
| --- | --- |
| `site/` | Resume web page (GitHub Pages): browse, PDF download, chatbot UI |
| `tools/dev/` | Dev commands behind `bazel run edit / sync / local / deploy` |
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
$ bazel run edit      # open the profile Claude Doc
$ bazel run sync      # profile Doc -> site/data/resume_kor.json -> PDF
$ bazel run local     # site on :8000 + chatbot worker on :8787
$ bazel run deploy    # terraform apply + git push origin master
```

See `tools/dev/README.md` for details.
