#!/usr/bin/env bash
# bazel run deploy
# 1) infra/terraform 을 apply 한다 (변경 내용을 보여 주고 확인을 받는다).
# 2) master 를 origin 에 push 한다. site/, worker/ 변경이 있으면 GitHub Actions 가 배포한다.
#
# 필요: terraform, infra/terraform 의 변수(terraform.tfvars 또는 TF_VAR_*), git push 권한
set -euo pipefail

cd "${BUILD_WORKSPACE_DIRECTORY:?bazel run 으로 실행하세요}"
branch="$(git branch --show-current)"
deploy_branch="${DEPLOY_BRANCH:-master}"

if [[ "$branch" != "$deploy_branch" ]]; then
  echo "현재 브랜치는 ${branch} 입니다. ${deploy_branch} 에서 실행하세요." >&2
  exit 1
fi
if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
  echo "커밋하지 않은 변경이 있습니다. 커밋하거나 정리한 뒤 실행하세요." >&2
  git status --short --untracked-files=no >&2
  exit 1
fi

echo "==> terraform apply (infra/terraform)"
terraform -chdir=infra/terraform init -input=false >/dev/null
terraform -chdir=infra/terraform apply

echo "==> git push origin ${deploy_branch}"
git push origin "$deploy_branch"
echo "배포 진행: gh run list -R jonghoonseo/resume -L 3"
