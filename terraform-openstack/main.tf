terraform {
  required_version = ">= 1.10.0"
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.53.0"
    }
  }
}

provider "openstack" {
  cloud = "openstack"
}


#security group met Terraform aanmaken als deze nog niet zou bestaan.
resource "openstack_networking_secgroup_v2" "ssh_access" {
  name        = "ssh_access"
  description = "My security group for remote ssh access"
}

resource "openstack_networking_secgroup_rule_v2" "SSH" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.ssh_access.id
}

resource "openstack_compute_instance_v2" "bastion" {
  count           = var.instance_count_bastion
  name            = "project-k8s-bastion"
  image_name      = var.image_name
  flavor_name     = var.flavor_name_bastion
  key_pair        = var.key_pair
  security_groups = [openstack_networking_secgroup_v2.ssh_access.name]
  user_data       = file("${path.module}/cloud-init-bastion.yaml")

  network {
    name = var.network_name_public
  }

  network {
    name        = var.network_name
    fixed_ip_v4 = var.local_ip_bastion
  }

}

resource "openstack_compute_instance_v2" "control_nodes" {
  count           = var.instance_count_controllers
  name            = "project-k8s-controller"
  image_name      = var.image_name
  flavor_name     = var.flavor_name_controllers
  key_pair        = var.key_pair
  security_groups = [openstack_networking_secgroup_v2.ssh_access.name]
  user_data       = file("${path.module}/cloud-init.yaml")

  network {
    name        = var.network_name
    fixed_ip_v4 = var.local_ip_k8s_controller_plane
  }
}

resource "openstack_compute_instance_v2" "worker_nodes" {
  count           = var.instance_count_workers
  name            = "project-k8s-worker-${count.index + 1}"
  image_name      = var.image_name
  flavor_name     = var.flavor_name_workers
  key_pair        = var.key_pair
  security_groups = [openstack_networking_secgroup_v2.ssh_access.name]
  user_data       = file("${path.module}/cloud-init.yaml")

  network {
    name        = var.network_name
    fixed_ip_v4 = var.local_ips_k8s_workers[count.index]
  }
}

