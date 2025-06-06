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

variable "project_id" {
  type        = string
  description = "The GCP project ID where ingestion resources are created. By default, all IAC resources are created here, unless `var.feeds_project_id` or `var.analysis_project_id` are set"
}

variable "analysis_project_id" {
  type        = string
  default     = ""
  description = "Optionally, set this variable to a separate project ID where log bucket and BQ dataset resources will be created. If the variable is not set, these resources will be created in the project specified by `var.project_id`"
}

variable "workload_project_id" {
  type        = string
  default     = ""
  description = "Optionally, set this variable to a separate project ID for the workload/Bindplane infrastructure. If the variable is not set, these resources will be created in the project specified by `var.project_id`"
}

variable "region" {
  type        = string
  description = "The GCP region where ingestion resources are created"
}

variable "log_router_parent_resource_type" {
  type        = string
  description = "The parent node for the Log Router resource."
  default     = "project"

  validation {
    condition     = contains(["organization", "folder", "project"], var.log_router_parent_resource_type)
    error_message = "value must be one of: 'organization', 'folder', or 'project'."
  }
}

variable "log_router_parent_resource_name" {
  type        = string
  description = "The name of the folder or organization for the log export. This must not be set when the log_router_parent_type is set to 'project'."
  default     = null
}

variable "log_router_filter_storage_to_secops" {
  type        = string
  description = "The log filter to match which logs are routed to SecOps through a GOOGLE_CLOUD_STORAGE_V2 feed. See https://cloud.google.com/logging/docs/view/building-queries for more information on building queries, and https://cloud.google.com/chronicle/docs/reference/feed-management-api#gc-storage-v2 for more information on types of feeds"
  default     = "log_id(\"cloudaudit.googleapis.com/activity\")"
}

variable "log_router_filter_pubsub_to_secops" {
  type        = string
  description = "The log filter to match which logs are routed to SecOps through a HTTPS_PUSH_GOOGLE_CLOUD_PUBSUB feed. See https://cloud.google.com/logging/docs/view/building-queries for more information on building queries, and https://cloud.google.com/chronicle/docs/reference/feed-management-api#pubsub for more information on types of feeds"
  default     = "labels.\"log.file.path\"=\"/var/log/apache.json\""
}

variable "log_router_filter_include_for_gcp" {
  type        = string
  description = "The log filter to match which logs are routed for analysis on GCP. See https://cloud.google.com/logging/docs/view/building-queries"
  default     = "log_id(\"cloudaudit.googleapis.com/activity\")"
}

variable "log_router_filter_exclude_from_default" {
  type        = string
  description = "The log filter to mitigate cost by excluding logs from Cloud Logging storage in the ingestion project. See https://cloud.google.com/logging/docs/view/building-queries"
  default     = "" # empty filter matches all logs by default
}

variable "log_analytics_retention" {
  type        = string
  description = "The value in days to retain logs in a Log Analytics enabled bucket, available to query through BigQuery"
  default     = "365"
}

variable "platformlogs_dataset_name" {
  type        = string
  description = "The name of the Linked BigQuery Dataset used to query against Log Analytics buckets from the BigQuery interface"
  default     = "platform_logs"
}

variable "network_ip_range" {
  type        = string
  description = "The CIDR range for the network"
  default     = "10.0.0.0/24"
}

variable "bindplane_agent_sa_name" {
  type        = string
  description = "The name of the Bindplane service account"
  default     = "bindplane-agent-sa"
}

variable "bindplane_version" {
  type        = string
  description = "The Bindplane version to install"
  default     = "1.76.4"
}

variable "flog_version" {
  type        = string
  description = "The Flog version to install"
  default     = "0.4.4"
}

variable "workload_vm_name" {
  type        = string
  description = "The name of the VM running the Bindplane agent"
  default     = "workload-bindplane"
}

variable "workload_vm_type" {
  type        = string
  description = "The type of the VM running the Bindplane agent"
  default     = "e2-small"
}

variable "workload_vm_image" {
  type        = string
  description = "The machine image of the VM running the Bindplane agent"
  default     = "debian-cloud/debian-12"
}

variable "secops_storage_feed_sa" {
  type        = string
  description = "The service account used by SecOps to read from a GOOGLE_CLOUD_STORAGE_V2 feed. If this variable is left blank, no IAM policy is set on the bucket."
  default     = ""
}

variable "secops_pubsub_feed_endpoint" {
  type        = string
  description = "The endpoint generated on SecOps after creating a feed with feedsourcetype HTTPS_PUSH_GOOGLE_CLOUD_PUBSUB."
  default     = ""
}
