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

locals {
  google_play_preview_publisher_credentials_json = base64decode(google_service_account_key.google_play_preview_publisher.private_key)
}

# The existing Secret Manager sync writes this version to the same name in Vault.
resource "google_secret_manager_secret" "google_play_preview_publisher" {
  project   = google_project.infra.project_id
  secret_id = "native-store-preview-play-publisher-service-account"

  replication {
    auto {}
  }

  depends_on = [google_project_service.project_service]
}

resource "google_secret_manager_secret_version" "google_play_preview_publisher" {
  secret                 = google_secret_manager_secret.google_play_preview_publisher.id
  secret_data_wo         = local.google_play_preview_publisher_credentials_json
  secret_data_wo_version = 1

  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [google_service_account_key.google_play_preview_publisher.id]
  }
}

output "google_play_preview_publisher_email" {
  description = "Service account email to invite to preview apps in Google Play Console."
  value       = google_service_account.google_play_preview_publisher.email
}

output "google_play_preview_publisher_credentials_json" {
  description = "Google Play preview publisher JSON for the corresponding Vault secret."
  value       = local.google_play_preview_publisher_credentials_json
  sensitive   = true
}

resource "google_service_account" "google_play_production_publisher" {
  account_id   = "suncoast-play-prod-upload"
  display_name = "Suncoast Google Play Production Publisher"
  description  = "Shared publisher for production apps on Google Play. App permissions are managed in Play Console."
  project      = google_project.infra.project_id

  depends_on = [google_project_service.project_service]
}

resource "google_service_account_key" "google_play_production_publisher" {
  service_account_id = google_service_account.google_play_production_publisher.name
  private_key_type   = "TYPE_GOOGLE_CREDENTIALS_FILE"
}

locals {
  google_play_production_publisher_credentials_json = base64decode(google_service_account_key.google_play_production_publisher.private_key)
}

# The existing Secret Manager sync writes this version to the same name in Vault.
resource "google_secret_manager_secret" "google_play_production_publisher" {
  project   = google_project.infra.project_id
  secret_id = "native-store-production-play-publisher-service-account"

  replication {
    auto {}
  }

  depends_on = [google_project_service.project_service]
}

resource "google_secret_manager_secret_version" "google_play_production_publisher" {
  secret                 = google_secret_manager_secret.google_play_production_publisher.id
  secret_data_wo         = local.google_play_production_publisher_credentials_json
  secret_data_wo_version = 1

  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [google_service_account_key.google_play_production_publisher.id]
  }
}

output "google_play_production_publisher_email" {
  description = "Service account email to invite to production apps in Google Play Console."
  value       = google_service_account.google_play_production_publisher.email
}
