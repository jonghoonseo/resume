variable "cloudflare_api_token" {
  description = "Cloudflare API 토큰 (Workers Scripts:Edit, Turnstile:Edit, Account Settings:Read 권한)"
  type        = string
  sensitive   = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare 계정 ID"
  type        = string
}

variable "workers_dev_subdomain" {
  description = "계정의 workers.dev 서브도메인 (대시보드 Workers & Pages 개요에 표시되는 <이름>.workers.dev 의 <이름>)"
  type        = string
}

variable "github_owner" {
  description = "GitHub 저장소 소유자"
  type        = string
  default     = "jonghoonseo"
}

variable "github_repository" {
  description = "이력서 저장소 이름"
  type        = string
  default     = "resume"
}

variable "github_token" {
  description = "GitHub 토큰 (repo의 Pages·Actions variables·secrets 쓰기 권한). 비워 두면 GITHUB_TOKEN 환경변수를 쓴다."
  type        = string
  sensitive   = true
  default     = null
}

variable "cloudflare_deploy_api_token" {
  description = "GitHub Actions 가 Worker 배포에 쓸 Cloudflare 토큰 (Workers Scripts:Edit). 비워 두면 cloudflare_api_token 을 쓴다."
  type        = string
  sensitive   = true
  default     = null
}

variable "anthropic_api_key" {
  description = "Claude API 키 (GitHub Secret 을 거쳐 Worker secret 으로 등록)"
  type        = string
  sensitive   = true
}

variable "site_domain" {
  description = "이력서 웹 사용자 도메인 (GitHub Pages custom domain)"
  type        = string
  default     = "resume.jseo.kr"
}

variable "worker_name" {
  description = "Worker 이름 (worker/wrangler.toml 의 name 과 같아야 함)"
  type        = string
  default     = "resume-chat"
}
