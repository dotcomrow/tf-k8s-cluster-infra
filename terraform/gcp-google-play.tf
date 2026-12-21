resource "google_service_account" "google_play_preview_publisher" {
  account_id   = "suncoast-play-preview-upload"
  display_name = "Suncoast Google Play Preview Publisher"
  description  = "Shared publisher for preview apps on Google Play. App permissions are managed in Play Console."
  project      = google_project.infra.project_id

  depends_on = [google_project_service.project_service]
}

output "google_play_preview_publisher_email" {
  description = "Service account email to invite to preview apps in Google Play Console."
  value       = google_service_account.google_play_preview_publisher.email
}
