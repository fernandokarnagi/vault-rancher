# vault-policy.hcl
# Vault policy for ccoevaulttest application
# This policy grants read access to secrets under secret/data/ccoevaulttest/*

# Read secrets from KV v2 engine
# Note: KV v2 uses 'data' prefix for actual secret data
path "secret/data/ccoevaulttest/*" {
  capabilities = ["read"]
}

# Read secret metadata (versions, etc.)
path "secret/metadata/ccoevaulttest/*" {
  capabilities = ["read", "list"]
}

# List secrets at the ccoevaulttest path
path "secret/metadata/ccoevaulttest" {
  capabilities = ["list"]
}
