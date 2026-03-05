terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

variable "network_name" {}

resource "docker_image" "vault" {
  name = "hashicorp/vault:1.15"
}

resource "docker_container" "vault" {
  name  = "vault"
  image = docker_image.vault.image_id

  ports {
    internal = 8200
    external = 8200
  }

  volumes {
    host_path      = abspath("${path.root}/../docker/vault/config")
    container_path = "/vault/config"
  }

  volumes {
    host_path      = abspath("${path.root}/../docker/vault/data")
    container_path = "/vault/data"
  }

  command = ["vault", "server", "-config=/vault/config/vault.hcl"]

  networks_advanced {
    name = var.network_name
  }
}