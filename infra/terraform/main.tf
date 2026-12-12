locals {
  pages_origin = "https://${var.site_domain}"
  pages_url    = "${local.pages_origin}/"
}

# ---------------------------------------------------------------------------
# Cloudflare: 봇 차단(Turnstile), 이용자·대화 저장소(D1)
# Worker 코드(worker/)는 Python Workers 라서 pywrangler 로 배포한다(.github/workflows/worker.yml).
# ---------------------------------------------------------------------------

resource "cloudflare_turnstile_widget" "resume_chat" {
  account_id = var.cloudflare_account_id
  name       = "resume-chat"
  domains    = [var.site_domain]
  mode       = "managed"
  region     = "world"
}

# 챗봇 이용자(이름·이메일·동의 시각)와 대화 기록. 스키마는 worker/migrations 에서 관리한다.
resource "cloudflare_d1_database" "resume_chat" {
  account_id = var.cloudflare_account_id
  name       = "resume-chat"

  read_replication = {
    mode = "disabled"
  }

  lifecycle {
    prevent_destroy = true # 개인정보와 대화 기록이 들어 있으므로 실수로 지우지 않게 한다.
  }
}

# ---------------------------------------------------------------------------
# GitHub: Pages(워크플로 배포) + 배포 워크플로가 읽는 저장소 변수·시크릿
# ---------------------------------------------------------------------------

# 사용자 도메인의 DNS(whois.co.kr)는 Terraform 밖에서 관리한다.
# 필요한 레코드: CNAME <site_domain> -> <github_owner>.github.io (output: pages_dns_record)
resource "github_repository_pages" "resume" {
  repository = var.github_repository
  build_type = "workflow"
  cname      = var.site_domain

  # 인증서는 GitHub 이 cname 기준으로 자동 발급·갱신한다.
  # 새 도메인은 DNS 등록 후 인증서가 발급(https_certificate.state = approved)된 뒤에 켤 수 있다.
  https_enforced = true
}

resource "github_actions_variable" "chat_api_url" {
  repository    = var.github_repository
  variable_name = "CHAT_API_URL"
  value         = "https://${var.worker_name}.${var.workers_dev_subdomain}.workers.dev"
}

resource "github_actions_variable" "turnstile_site_key" {
  repository    = var.github_repository
  variable_name = "TURNSTILE_SITE_KEY"
  value         = cloudflare_turnstile_widget.resume_chat.sitekey
}

resource "github_actions_variable" "cloudflare_account_id" {
  repository    = var.github_repository
  variable_name = "CLOUDFLARE_ACCOUNT_ID"
  value         = var.cloudflare_account_id
}

resource "github_actions_variable" "d1_database_id" {
  repository    = var.github_repository
  variable_name = "D1_DATABASE_ID"
  value         = cloudflare_d1_database.resume_chat.id
}

# worker.yml 이 Worker 배포와 시크릿 등록에 쓴다.
resource "github_actions_secret" "cloudflare_api_token" {
  repository      = var.github_repository
  secret_name     = "CLOUDFLARE_API_TOKEN"
  value           = coalesce(var.cloudflare_deploy_api_token, var.cloudflare_api_token)
}

resource "github_actions_secret" "anthropic_api_key" {
  repository      = var.github_repository
  secret_name     = "ANTHROPIC_API_KEY"
  value           = var.anthropic_api_key
}

resource "github_actions_secret" "turnstile_secret" {
  repository      = var.github_repository
  secret_name     = "TURNSTILE_SECRET"
  value           = cloudflare_turnstile_widget.resume_chat.secret
}
