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

module "log_router_gcs" {
  source  = "terraform-google-modules/log-export/google"
  version = "~> 11.0"

  log_sink_name          = "log-sink-gcs-${random_string.suffix.result}"
  destination_uri        = module.log_destination_gcs.destination_uri
  filter                 = var.log_router_filter_storage_to_secops
  parent_resource_type   = var.log_router_parent_resource_type
  parent_resource_id     = local.parent_resource_id
  unique_writer_identity = true
  include_children       = true
}

module "log_destination_gcs" {
  source                   = "terraform-google-modules/log-export/google//modules/storage"
  version                  = "~> 11.0"
  storage_bucket_name      = "${var.project_id}-secops-ingestion-bucket"
  log_sink_writer_identity = module.log_router_gcs.writer_identity
  project_id               = var.project_id
  location                 = var.region
  force_destroy            = true # for development only, not recommended in real deployments

  lifecycle_rules = [
    { # delete objects in the bucket 1 day after they are created
      action = {
        type = "Delete"
      }
      condition = {
        age        = 1
        with_state = "ANY"
      }
    }
  ]
}

resource "google_storage_bucket_iam_binding" "secops_sa" {
  count = length(var.secops_storage_feed_sa) > 0 ? 1 : 0

  bucket = module.log_destination_gcs.resource_name
  role   = "roles/storage.admin"
  members = [
    "serviceAccount:${var.secops_storage_feed_sa}",
  ]
}
