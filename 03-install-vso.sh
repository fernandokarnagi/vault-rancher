#!/bin/bash
# 03-install-vso.sh - Install Vault Secrets Operator via Helm
# Prerequisites: kubectl and helm must be configured

set -e

echo "============================================"
echo "Step 3: Install Vault Secrets Operator (VSO)"
echo "============================================"

# Check prerequisites
if [ -z "${VSO_NAMESPACE}" ]; then
    echo "ERROR: Environment variables not set. Run: source ./00-set-env.sh"
    exit 1
fi

echo ""
echo "Installing VSO in namespace: ${VSO_NAMESPACE}"
echo ""

# Create VSO namespace
echo "[1/4] Creating namespace '${VSO_NAMESPACE}'..."
kubectl create namespace ${VSO_NAMESPACE} 2>/dev/null || \
    echo "  -> Namespace '${VSO_NAMESPACE}' already exists (this is OK)"
echo ""

# Add HashiCorp Helm repository
echo "[2/4] Adding HashiCorp Helm repository..."
helm repo add hashicorp https://helm.releases.hashicorp.com 2>/dev/null || \
    echo "  -> Repository already added (this is OK)"
helm repo update
echo ""

# Install Vault Secrets Operator
echo "[3/4] Installing Vault Secrets Operator..."
helm upgrade --install vault-secrets-operator hashicorp/vault-secrets-operator \
    --namespace ${VSO_NAMESPACE} \
    --set defaultVaultConnection.enabled=false \
    --set defaultAuthMethod.enabled=false \
    --wait

echo ""

# Verify installation
echo "[4/4] Verifying VSO installation..."
echo ""
echo "VSO Pods:"
kubectl get pods -n ${VSO_NAMESPACE}
echo ""
echo "VSO CRDs installed:"
kubectl get crd | grep vault || echo "  -> No Vault CRDs found (this might indicate an issue)"

echo ""
echo "============================================"
echo "VSO Installation Complete!"
echo "============================================"
echo ""
echo "Installed Components:"
echo "  - Vault Secrets Operator controller"
echo "  - Custom Resource Definitions (CRDs):"
echo "    - VaultConnection"
echo "    - VaultAuth"
echo "    - VaultStaticSecret"
echo "    - VaultDynamicSecret"
echo "    - VaultPKISecret"
echo ""
echo "Next step: Run ./04-create-vault-connection.sh"
echo ""
