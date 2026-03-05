terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

variable "network_name" {}

resource "docker_image" "jenkins" {
  name = "custom-jenkins"
  build {
    context = "${path.module}"
  }
}

resource "docker_container" "jenkins" {
  name  = "jenkins"
  image = docker_image.jenkins.image_id

  ports {
    internal = 8080
    external = 8081
  }

  networks_advanced {
    name = var.network_name
  }
}