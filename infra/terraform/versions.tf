terraform {
  required_version = ">= 1.5"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }

  # 상태 파일은 기본적으로 로컬(terraform.tfstate)에 둔다. Anthropic 키 등 시크릿이 들어가므로
  # 저장소에 커밋하지 않는다(.gitignore). 원격 백엔드가 필요하면 backend 블록을 추가한다.
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

provider "github" {
  owner = var.github_owner
  token = var.github_token
}
