resource "google_service_account" "google_play_preview_publisher" {
  account_id   = "suncoast-play-preview-upload"
  display_name = "Suncoast Google Play Preview Publisher"
  description  = "Shared publisher for preview apps on Google Play. App permissions are managed in Play Console."
  project      = google_project.infra.project_id

  depends_on = [google_project_service.project_service]
}

resource "google_service_account_key" "google_play_preview_publisher" {
  service_account_id = google_service_account.google_play_preview_publisher.name
  private_key_type   = "TYPE_GOOGLE_CREDENTIALS_FILE"
}

output "google_play_preview_publisher_email" {
  description = "Service account email to invite to preview apps in Google Play Console."
  value       = google_service_account.google_play_preview_publisher.email
}

output "google_play_preview_publisher_credentials_json" {
  description = "Google Play preview publisher JSON for the corresponding Vault secret."
  value       = base64decode(google_service_account_key.google_play_preview_publisher.private_key)
  sensitive   = true
}
