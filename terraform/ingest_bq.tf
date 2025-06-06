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

resource "random_string" "suffix" {
  length  = 4
  upper   = false
  special = false
}

module "log_router_logbucket" {
  source  = "terraform-google-modules/log-export/google"
  version = "~> 11.0"

  log_sink_name   = "log-sink-logbucket-${random_string.suffix.result}"
  destination_uri = module.log_destination_loganalytics.destination_uri
  filter          = var.log_router_filter_include_for_gcp

  parent_resource_type   = var.log_router_parent_resource_type
  parent_resource_id     = local.parent_resource_id
  unique_writer_identity = true
  include_children       = true
}

module "log_destination_loganalytics" {
  name                     = "unified-secops-logbucket-${random_string.suffix.result}"
  source                   = "terraform-google-modules/log-export/google//modules/logbucket"
  version                  = "~> 11.0"
  log_sink_writer_identity = module.log_router_gcs.writer_identity
  #log_sink_writer_identity = module.log_router_logbucket.writer_identity
  # There is no writerIdentity produced by the logsink for logbuckets? Might be a CFT provider issue, but I"m working around it by using the service account already established by others

  project_id       = local.analysis_project_id
  enable_analytics = true
  retention_days   = var.log_analytics_retention
  location         = var.region
}

resource "google_logging_linked_dataset" "loganalytics_dataset" {
  link_id  = var.platformlogs_dataset_name
  bucket   = module.log_destination_loganalytics.destination_uri
  parent   = "projects/${local.analysis_project_id}"
  location = var.region
}


resource "google_logging_project_exclusion" "exclude_dupes_in_default" {
  name        = "exclude-dupes-in-default"
  description = "Exclude all logs from the _Default bucket to prevent double storage of logs in the LogAnalytics bucket"
  filter      = "*"
  project     = var.project_id
}
