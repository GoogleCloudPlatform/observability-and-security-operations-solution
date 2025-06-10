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

locals {

  workload_project_id = length(var.workload_project_id) > 0 ? var.workload_project_id : var.project_id

  bindplane_config_content = templatefile("${path.module}/vm-install-files/bindplane-config.tftpl", {
    bindplane_destination_project = local.workload_project_id
  })

  startup_script = templatefile("${path.module}/vm-install-files/startup.tftpl", {
    bindplane_config  = local.bindplane_config_content,
    bindplane_version = var.bindplane_version,
    flog_version      = var.flog_version
  })
}

resource "google_service_account" "bindplane_agent_sa" {
  project      = local.workload_project_id
  account_id   = var.bindplane_agent_sa_name
  display_name = "Bindplane Agent Service Account"
}

resource "google_project_iam_member" "bindplane_agent_sa_iam_logging" {
  project = local.workload_project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.bindplane_agent_sa.email}"
}

resource "google_project_iam_member" "bindplane_agent_sa_iam_metrics" {
  project = local.workload_project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.bindplane_agent_sa.email}"
}

data "google_compute_zones" "regional_zones" {
  project = var.project_id
  region  = var.region
}

resource "google_compute_instance" "workload_vm" {
  project      = local.workload_project_id
  name         = var.workload_vm_name
  machine_type = var.workload_vm_type
  zone         = data.google_compute_zones.regional_zones.names[1]

  boot_disk {
    initialize_params {
      image = var.workload_vm_image
      size  = 10
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.workload_subnetwork.id
  }

  metadata_startup_script = local.startup_script

  service_account {
    email  = google_service_account.bindplane_agent_sa.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot = true
  }

  allow_stopping_for_update = true
}
