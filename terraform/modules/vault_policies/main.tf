resource "vault_policy" "jenkins" {
  name = "jenkins-policy"

  policy = <<EOT
path "kv/data/*" {
  capabilities = ["read"]
}
EOT
}