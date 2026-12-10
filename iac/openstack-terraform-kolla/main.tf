# Tenant bootstrap on an existing OpenStack cloud (deployed with Kolla-Ansible, see kolla-globals.yml).
# Creates: tenant network, subnet, router to the external network, security group, and one instance.
# Credentials come from the usual OS_* environment variables or clouds.yaml; nothing is hard-coded.
terraform {
  required_version = ">= 1.5"
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 3.0"
    }
  }
}

provider "openstack" {}

variable "external_network" { default = "public" }
variable "image_name"       { default = "ubuntu-22.04" }
variable "flavor_name"      { default = "m1.medium" }
variable "key_pair"         { description = "Existing keypair name" }

resource "openstack_networking_network_v2" "tenant" {
  name           = "tenant-net"
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "tenant" {
  name            = "tenant-subnet"
  network_id      = openstack_networking_network_v2.tenant.id
  cidr            = "10.30.0.0/24"
  ip_version      = 4
  dns_nameservers = ["1.1.1.1", "8.8.8.8"]
}

data "openstack_networking_network_v2" "external" {
  name = var.external_network
}

resource "openstack_networking_router_v2" "edge" {
  name                = "tenant-router"
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "edge" {
  router_id = openstack_networking_router_v2.edge.id
  subnet_id = openstack_networking_subnet_v2.tenant.id
}

resource "openstack_networking_secgroup_v2" "web" {
  name        = "web-sg"
  description = "SSH and HTTPS in"
}

resource "openstack_networking_secgroup_rule_v2" "ssh" {
  security_group_id = openstack_networking_secgroup_v2.web.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "10.0.0.0/8" # restrict to your admin range
}

resource "openstack_networking_secgroup_rule_v2" "https" {
  security_group_id = openstack_networking_secgroup_v2.web.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 443
  port_range_max    = 443
  remote_ip_prefix  = "0.0.0.0/0"
}

resource "openstack_compute_instance_v2" "app" {
  name            = "app-01"
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.key_pair
  security_groups = [openstack_networking_secgroup_v2.web.name]

  network {
    uuid = openstack_networking_network_v2.tenant.id
  }

  depends_on = [openstack_networking_router_interface_v2.edge]
}

output "instance_ip" {
  value = openstack_compute_instance_v2.app.access_ip_v4
}
