# Vault Secrets Operator (VSO) with Rancher Kubernetes

This guide demonstrates how to use HashiCorp Vault Secrets Operator to securely inject KV2 secrets into Kubernetes pods using AppRole authentication.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Rancher Kubernetes                          │
│  ┌────────────────────────┐    ┌────────────────────────────────┐  │
│  │ vault-secrets-operator │    │      ccoevaulttest namespace   │  │
│  │       namespace        │    │  ┌──────────────────────────┐  │  │
│  │  ┌──────────────────┐  │    │  │   VaultStaticSecret      │  │  │
│  │  │ VSO Controller   │◄─┼────┼──┤   (syncs secrets)        │  │  │
│  │  └────────┬─────────┘  │    │  └──────────────────────────┘  │  │
│  │           │            │    │  ┌──────────────────────────┐  │  │
│  │  ┌────────▼─────────┐  │    │  │   K8s Secret (synced)    │  │  │
│  │  │ VaultConnection  │  │    │  └──────────────────────────┘  │  │
│  │  │ VaultAuth        │  │    │  ┌──────────────────────────┐  │  │
│  │  │ (AppRole)        │  │    │  │   Test Pod               │  │  │
│  │  └────────┬─────────┘  │    │  │   (consumes secret)      │  │  │
│  └───────────┼────────────┘    │  └──────────────────────────┘  │  │
│              │                 └────────────────────────────────┘  │
└──────────────┼──────────────────────────────────────────────────────┘
               │ AppRole Auth
               ▼
┌──────────────────────────────────┐
│  HashiCorp Vault                 │
│  ┌────────────────────────────┐  │
│  │ KV2 Engine: secret/        │  │
│  │ AppRole Auth               │  │
│  └────────────────────────────┘  │
└──────────────────────────────────┘
```

## Quick Start

```bash
# 1. Make scripts executable
bash make-executable.sh

# 2. Edit 00-set-env.sh to set your VAULT_TOKEN
vi 00-set-env.sh

# 3. Source environment variables
source ./00-set-env.sh

# 4. Run scripts in order
./01-setup-vault-kv2.sh
./02-setup-vault-approle-auth.sh
./03-install-vso.sh
./04-create-vault-connection.sh
./05-create-vault-auth.sh
./06-create-vault-static-secret.sh
./07-deploy-test-app.sh
./08-verify.sh

# Cleanup (when done testing)
./99-cleanup.sh
```

## Scripts Overview

| Script | Description |
|--------|-------------|
| `00-set-env.sh` | Set environment variables (source this first) |
| `01-setup-vault-kv2.sh` | Enable KV2 engine and create sample secrets |
| `02-setup-vault-approle-auth.sh` | Configure AppRole authentication in Vault |
| `03-install-vso.sh` | Install Vault Secrets Operator via Helm |
| `04-create-vault-connection.sh` | Create VaultConnection resource |
| `05-create-vault-auth.sh` | Create VaultAuth resource (AppRole) |
| `06-create-vault-static-secret.sh` | Create VaultStaticSecret to sync secrets |
| `07-deploy-test-app.sh` | Deploy test application consuming secrets |
| `08-verify.sh` | Verify the setup is working |
| `99-cleanup.sh` | Clean up all resources |

## How It Works

### 1. VaultConnection
Defines how to connect to Vault server (address, TLS settings).

### 2. VaultAuth (AppRole)
Defines how to authenticate with Vault using AppRole method:
- `roleId`: Identifies the AppRole role
- `secretRef`: References a K8s Secret containing the secret_id

### 3. VaultStaticSecret
Syncs Vault secrets to Kubernetes Secrets that pods can consume.

## Why AppRole Instead of Kubernetes Auth?

When Vault runs **external** to the Kubernetes cluster (like in this setup):
- Vault cannot easily reach the Kubernetes API for token validation
- Rancher proxy may not forward TokenReview API calls properly
- AppRole is simpler and more reliable for external Vault

AppRole authentication:
- Does not require Vault to call back to Kubernetes
- Uses role_id + secret_id stored in a K8s Secret
- VSO reads credentials and authenticates directly with Vault

## Security Benefits

- **No hardcoded tokens**: Authentication uses AppRole credentials stored in K8s Secrets
- **Automatic rotation**: VSO refreshes secrets periodically
- **Least privilege**: Vault policies limit access to specific secret paths
- **Audit trail**: All secret access is logged in Vault

## Troubleshooting

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues and solutions.

### Quick Debug Commands

```bash
# Check VSO controller logs
kubectl logs -n vault-secrets-operator -l app.kubernetes.io/name=vault-secrets-operator

# Check VaultAuth status
kubectl get vaultauth -n ccoevaulttest -o yaml

# Check VaultStaticSecret status
kubectl get vaultstaticsecret -n ccoevaulttest -o yaml

# Check synced secret
kubectl get secret app-secret -n ccoevaulttest -o yaml
```

## References

- [Vault Secrets Operator Documentation](https://developer.hashicorp.com/vault/docs/platform/k8s/vso)
- [Vault AppRole Auth Method](https://developer.hashicorp.com/vault/docs/auth/appRole)
- [KV Secrets Engine v2](https://developer.hashicorp.com/vault/docs/secrets/kv/kv-v2)
