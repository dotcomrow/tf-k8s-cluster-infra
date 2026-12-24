provider "google-beta" {
  alias                 = "firebase"
  region                = var.region
  project               = google_project.infra.project_id
  billing_project       = google_project.infra.project_id
  user_project_override = true
}

resource "google_project_service" "firebase_push" {
  for_each = toset([
    "firebase.googleapis.com",
    "firebaseinstallations.googleapis.com",
    "fcm.googleapis.com",
    "serviceusage.googleapis.com",
  ])

  project            = google_project.infra.project_id
  service            = each.key
  disable_on_destroy = false
}

resource "google_firebase_project" "push" {
  provider = google-beta.firebase
  project  = google_project.infra.project_id

  depends_on = [google_project_service.firebase_push]
}

resource "google_firebase_android_app" "internal_preview" {
  provider     = google-beta.firebase
  project      = google_firebase_project.push.project
  display_name = "Suncoast Internal Preview"
  package_name = "systems.suncoast.internal.preview"

  deletion_policy = "PREVENT"
}

data "google_firebase_android_app_config" "internal_preview" {
  provider = google-beta.firebase
  project  = google_firebase_project.push.project
  app_id   = google_firebase_android_app.internal_preview.app_id
}

locals {
  internal_preview_firebase = jsondecode(base64decode(data.google_firebase_android_app_config.internal_preview.config_file_contents))
  internal_preview_android = one([
    for client in local.internal_preview_firebase.client : client
    if client.client_info.android_client_info.package_name == google_firebase_android_app.internal_preview.package_name
  ])
}

resource "google_service_account" "preview_fcm_sender" {
  project      = google_project.infra.project_id
  account_id   = "suncoast-preview-fcm"
  display_name = "Suncoast Preview Android notification sender"
}

resource "google_project_iam_custom_role" "preview_fcm_send" {
  project     = google_project.infra.project_id
  role_id     = "suncoastPreviewFcmSend"
  title       = "Suncoast Preview FCM send"
  permissions = ["cloudmessaging.messages.create"]
}

resource "google_project_iam_member" "preview_fcm_send" {
  project = google_project.infra.project_id
  role    = google_project_iam_custom_role.preview_fcm_send.name
  member  = google_service_account.preview_fcm_sender.member
}

resource "google_service_account_key" "preview_fcm_sender" {
  service_account_id = google_service_account.preview_fcm_sender.name
  private_key_type   = "TYPE_GOOGLE_CREDENTIALS_FILE"
}

resource "google_secret_manager_secret" "preview_fcm" {
  for_each = toset([
    "platform-notification-fcm-preview-service-account",
    "platform-notification-fcm-preview-android-options",
  ])
  project   = google_project.infra.project_id
  secret_id = each.key
  replication {
    auto {}
  }
  depends_on = [google_project_service.project_service]
}

resource "google_secret_manager_secret_version" "preview_fcm_sender" {
  secret                 = google_secret_manager_secret.preview_fcm["platform-notification-fcm-preview-service-account"].id
  secret_data_wo         = base64decode(google_service_account_key.preview_fcm_sender.private_key)
  secret_data_wo_version = 1
  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [google_service_account_key.preview_fcm_sender.id]
  }
}

resource "google_secret_manager_secret_version" "preview_fcm_options" {
  secret = google_secret_manager_secret.preview_fcm["platform-notification-fcm-preview-android-options"].id
  secret_data = jsonencode({
    projectId = local.internal_preview_firebase.project_info.project_id
    senderId  = local.internal_preview_firebase.project_info.project_number
    appId     = local.internal_preview_android.client_info.mobilesdk_app_id
    apiKey    = local.internal_preview_android.api_key[0].current_key
    packageId = google_firebase_android_app.internal_preview.package_name
  })
  lifecycle {
    create_before_destroy = true
  }
}
