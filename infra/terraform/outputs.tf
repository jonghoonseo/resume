output "pages_url" {
  description = "이력서 웹 주소"
  value       = local.pages_url
}

output "pages_dns_record" {
  description = "whois.co.kr 에 등록할 DNS 레코드"
  value       = "CNAME ${var.site_domain} -> ${var.github_owner}.github.io"
}

output "chat_api_url" {
  description = "챗 프록시(Worker) 주소"
  value       = github_actions_variable.chat_api_url.value
}

output "turnstile_site_key" {
  description = "Turnstile 사이트 키 (공개값)"
  value       = cloudflare_turnstile_widget.resume_chat.sitekey
}

output "d1_database_id" {
  description = "이용자·대화 기록 D1 데이터베이스 ID"
  value       = cloudflare_d1_database.resume_chat.id
}
