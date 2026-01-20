# Allow the app to read its own secrets
path "secret/data/myapp/*" {
  capabilities = ["read"]
}

# Allow the app to list available secrets (not read values)
path "secret/metadata/myapp/*" {
  capabilities = ["list"]
}

# Deny everything else
path "*" {
  capabilities = ["deny"]
}
