terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    vault = {
      source = "hashicorp/vault"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

provider "vault" {
  address         = "http://localhost:8200"
  skip_tls_verify = true
  token           = var.vault_root_token
}