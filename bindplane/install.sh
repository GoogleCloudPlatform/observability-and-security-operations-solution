#!/bin/bash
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

export BINDPLANE_VERSION=1.76.3

wget https://github.com/observIQ/bindplane-otel-collector/releases/download/v${BINDPLANE_VERSION}/observiq-otel-collector_v${BINDPLANE_VERSION}_linux_amd64.deb

sudo dpkg -i --force-overwrite ./observiq-otel-collector_v${BINDPLANE_VERSION}_linux_amd64.deb
sudo systemctl enable --now observiq-otel-collector

echo Now configure Bindplane via: /opt/observiq-otel-collector/config.yaml
echo Then restart: sudo systemctl restart observiq-otel-collector
echo You can view logs via: sudo tail -F /opt/observiq-otel-collector/log/collector.log
