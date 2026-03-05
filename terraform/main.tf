module "network" {
  source = "./modules/docker_network"
}

module "vault_container" {
  source       = "./modules/vault_container"
  network_name = "vault_net"
}

module "jenkins_container" {
  source       = "./modules/jenkins_container"
  network_name = "vault_net"
}

module "vault_secrets" {
  source = "./modules/vault_secrets"
}

module "vault_policy" {
  source = "./modules/vault_policies"
}

module "vault_auth" {
  source = "./modules/vault_auth"
}