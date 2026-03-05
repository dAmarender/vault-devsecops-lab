# AI Coding Agent Instructions for Vault DevSecOps Lab

## Architecture Overview

This is a **containerized secrets management lab** using Vault, Jenkins, and Docker orchestrated by Terraform. The project demonstrates:
- **Container Orchestration**: Docker containers (Vault, Jenkins) on a custom network (`vault_net`)
- **Infrastructure as Code**: Terraform manages all infrastructure and Vault configuration
- **Secrets Management**: AppRole auth backend for Jenkins→Vault integration, KV v2 secret store
- **Raft Storage**: Vault uses integrated storage (no external database) with persistent volumes

### Component Architecture
```
terraform/ (root module orchestrates)
  └─ 6 child modules:
     ├─ docker_network → Creates shared network
     ├─ vault_container → HashiCorp Vault 1.15 with Raft storage
     ├─ jenkins_container → Jenkins CI/CD agent on same network
     ├─ vault_secrets → KV v2 mount for storing credentials
     ├─ vault_auth → AppRole backend for Jenkins authentication
     └─ vault_policies → RBAC policies (jenkins-policy on jenkins-role)
```

**Data Flow**: Jenkins (on vault_net) → requests secrets via AppRole → Vault KV store

## Critical Setup Workflows

### First-Time Infrastructure Deployment
1. **terraform init** - Downloads Docker provider (kreuzwerker/docker ~3.0)
2. **terraform apply** - Creates network, containers, mounts vault.hcl config
3. **docker exec -it vault vault operator init** - Generates 5 unseal keys + root token (manual step, not automated)
4. **docker exec -it vault vault operator unseal** - Run 3x with keys 1-3 to reach quorum
5. **terraform apply -var="vault_root_token=<TOKEN>"** - Provisions secrets, auth, policies using root token

### Important: Vault Initialization is Manual
- `terraform apply` does NOT auto-initialize Vault (no unsealing logic in TF modules)
- Root token MUST be captured from step 3 output and passed back to step 5
- Stored unseal keys in README.md are **example keys only** - real deployments need secure vaults

## Key Files & Patterns

### Terraform Patterns
- **No providers.tf found** - check outputs.tf for exposed outputs
- **Modules use minimal vars** - e.g., `vault_container` only takes `network_name` parameter
- **Docker provider config** - use `docker_image.vault.image_id` for deterministic image references
- **Vault config injection** - bind mount `docker/vault/config/vault.hcl` → `/vault/config` in container

### Vault Configuration
- **vault.hcl** - Disables TLS (`tls_disable = 1`), uses Raft storage at `/vault/data`, listens on 0.0.0.0:8200
- **AppRole backend** - Jenkins authenticates via role ID + secret ID (not shown in current modules - likely added via terraform)
- **KV v2 mount** - Secrets stored at `kv/` path with versioning enabled

### Jenkins Integration
- **Environment var**: `VAULT_ADDR = "http://vault:8200"` set in Jenkinsfile
- **Network**: Jenkins container shares `vault_net` with Vault (DNS: `vault:8200` resolves)
- **Credential Flow** (expected): AppRole login → receive token → request secrets from `kv/` mount

## Development Conventions

### Testing & Debugging
- **Vault UI**: http://localhost:8200 (test secret retrieval, policy validation)
- **Jenkins UI**: http://localhost:8081 (monitor pipeline logs)
- **Container logs**: `docker logs vault` or `docker logs jenkins` for troubleshooting
- **Vault CLI in container**: `docker exec -it vault vault <command>` (e.g., `vault auth list`, `vault secrets list`)

### Common TF Variables
- `vault_root_token` - Required for second `terraform apply` to authorize Vault resources
- `network_name` - Hardcoded to `"vault_net"` in main.tf modules (update if multi-env support needed)

### Secrets Path Convention
- KV v2 mounts use path prefix: `kv/data/<secret_name>` (API returns metadata + versions)
- Jenkins policies reference `jenkins-policy` - restrict to specific secret paths

## When Modifying This Codebase

- **Adding secrets**: Update `vault_secrets/main.tf` with new `vault_generic_secret` or `vault_kv_secret_v2` resources
- **Adding policies**: Update `vault_policies/main.tf` with new `vault_policy` resources; map to roles in `vault_auth/main.tf`
- **Debugging container networking**: Test from Jenkins: `docker exec -it jenkins curl http://vault:8200/ui/`
- **Re-initializing Vault**: Destroy container & volume, re-run init workflow (keys will change)

## External Dependencies
- **Terraform Providers**: `kreuzwerker/docker` (3.6.2 in .terraform/), `vault` (must be added if not present)
- **Docker Images**: `hashicorp/vault:1.15`, Jenkins image (TBD in jenkins_container module)
- **Network**: Custom Docker bridge `vault_net` (managed by docker_network module)
