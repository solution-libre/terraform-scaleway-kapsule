# Copyright 2020-2023 Particule.io
# Copyright 2024-2026 Solution Libre
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

resource "scaleway_k8s_pool" "this" {
  for_each               = local.node_pools
  region                 = var.region
  zone                   = try(each.value.zone, null)
  cluster_id             = scaleway_k8s_cluster.this.id
  name                   = "${each.key}${each.value.use_random_pet_suffix ? "-${random_pet.this[each.key].id}" : ""}"
  node_type              = try(each.value.node_type, null)
  size                   = try(each.value.size, null)
  min_size               = try(each.value.min_size, null)
  max_size               = try(each.value.max_size, null)
  autoscaling            = try(each.value.autoscaling, null)
  autohealing            = try(each.value.autohealing, null)
  container_runtime      = try(each.value.container_runtime, null)
  placement_group_id     = try(each.value.placement_group_id, null)
  kubelet_args           = try(each.value.kubelet_args, null)
  public_ip_disabled     = try(each.value.public_ip_disabled, null)
  root_volume_type       = try(each.value.root_volume_type, null)
  root_volume_size_in_gb = try(each.value.root_volume_size_in_gb, null)
  security_group_id      = length(try(each.value.security_group_rules, [])) > 0 ? scaleway_instance_security_group.this[each.key].id : null

  labels = try(each.value.labels, null)

  dynamic "taints" {
    for_each = try(each.value.taints, [])

    content {
      key    = taints.value.key
      value  = try(taints.value.value, null)
      effect = taints.value.effect
    }
  }

  dynamic "startup_taints" {
    for_each = try(each.value.startup_taints, [])

    content {
      key    = startup_taints.value.key
      value  = try(startup_taints.value.value, null)
      effect = startup_taints.value.effect
    }
  }

  upgrade_policy {
    max_surge       = try(each.value.upgrade_policy.max_surge, null)
    max_unavailable = try(each.value.upgrade_policy.max_unavailable, null)
  }
  wait_for_pool_ready = try(each.value.wait_for_pool_ready, null)
  tags                = distinct(compact(concat(try(each.value.tags, null), var.tags)))

  lifecycle {
    create_before_destroy = true
  }
}

resource "random_pet" "this" {
  for_each = local.node_pools

  keepers = {
    placement_group_id = try(each.value.placement_group_id, null)
    zone               = try(each.value.zone, null)
    container_runtime  = try(each.value.container_runtime, null)
    node_type          = try(each.value.node_type, null)
  }
}
