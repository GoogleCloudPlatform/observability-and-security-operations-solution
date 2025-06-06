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

resource "google_compute_network" "workload_network" {
  name                    = "workload-network"
  project                 = local.workload_project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "workload_subnetwork" {
  name                     = "workload-subnetwork"
  project                  = local.workload_project_id
  region                   = var.region
  network                  = google_compute_network.workload_network.id
  ip_cidr_range            = var.network_ip_range
  private_ip_google_access = true
}

resource "google_compute_router" "workload_network_router" {
  name    = "workload-network-router"
  project = local.workload_project_id
  region  = var.region
  network = google_compute_network.workload_network.id
}

resource "google_compute_router_nat" "workload_subnetwork_nat" {
  name                               = "workload-network-nat"
  project                            = local.workload_project_id
  router                             = google_compute_router.workload_network_router.name
  region                             = google_compute_router.workload_network_router.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_firewall" "rules" {
  project       = local.workload_project_id
  network       = google_compute_network.workload_network.id
  name          = "ssh"
  description   = "Allow SSH from Identity-Aware Proxy"
  source_ranges = ["35.235.240.0/20"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
