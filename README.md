# Vault DevSecOps Production Lab

## Run Instructions

### 1. Start Infrastructure

cd terraform
terraform init
terraform apply

### 2. Initialize Vault

docker exec -it vault vault operator init

### 3. Unseal Vault

docker exec -it vault vault operator unseal

Run unseal 3 times.

### 4. Apply Vault Config

terraform apply -var="vault_root_token=<ROOT_TOKEN>"

Vault UI: http://localhost:8200
Jenkins UI: http://localhost:8081