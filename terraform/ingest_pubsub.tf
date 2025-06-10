# Copyright 2025 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

module "log_router_pubsub" {
  source  = "terraform-google-modules/log-export/google"
  version = "~> 11.0"

  log_sink_name          = "log-sink-pubsub-${random_string.suffix.result}"
  destination_uri        = module.log_destination_pubsub.destination_uri
  filter                 = var.log_router_filter_pubsub_to_secops
  parent_resource_type   = var.log_router_parent_resource_type
  parent_resource_id     = local.parent_resource_id
  unique_writer_identity = true
  include_children       = true
}

module "log_destination_pubsub" {
  source  = "terraform-google-modules/log-export/google//modules/pubsub"
  version = "~> 11.0"

  topic_name               = "secops-ingestion-topic"
  log_sink_writer_identity = module.log_router_pubsub.writer_identity
  project_id               = var.project_id
}

resource "google_pubsub_subscription" "push_to_secops" {
  count = length(var.secops_pubsub_feed_endpoint) > 0 ? 1 : 0

  name    = "secops-push-sub"
  topic   = module.log_destination_pubsub.resource_id
  project = var.project_id

  push_config {
    push_endpoint = var.secops_pubsub_feed_endpoint
    oidc_token {
      service_account_email = google_service_account.pubsub_jwt_writer.unique_id
    }
  }
}

resource "google_service_account" "pubsub_jwt_writer" {
  account_id   = "jwt-writer"
  display_name = "Used for authenticating a PubSub subscription to a SecOps endpoint"
  project      = var.project_id
}
