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

resource "openstack_compute_instance_v2" "bastion" {
  count           = var.instance_count_bastion
  name            = "project-k8s-bastion"
  image_name      = var.image_name
  flavor_name     = var.flavor_name_bastion
  key_pair        = var.key_pair
  security_groups = ["remote-access"]

  network {
    name = var.network_name_public
  }

  network {
    name = var.network_name
  }

}

resource "openstack_compute_instance_v2" "control_nodes" {
  count           = var.instance_count_controllers
  name            = "project-k8s-controller"
  image_name      = var.image_name
  flavor_name     = var.flavor_name_controllers
  key_pair        = var.key_pair
  security_groups = ["remote-access"]

  network {
    name = var.network_name
  }
}

resource "openstack_compute_instance_v2" "worker_nodes" {
  count           = var.instance_count_workers
  name            = "project-k8s-worker-${count.index + 1}"
  image_name      = var.image_name
  flavor_name     = var.flavor_name_workers
  key_pair        = var.key_pair
  security_groups = ["remote-access"]

  network {
    name = var.network_name
  }
}

