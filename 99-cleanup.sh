#!/bin/bash
# 99-cleanup.sh - Clean up all resources created by this demo
# Run this when you're done testing or want to start fresh

set -e

echo "============================================"
echo "Cleanup: Remove All Demo Resources"
echo "============================================"

# Check prerequisites
if [ -z "${APP_NAMESPACE}" ]; then
    echo "WARNING: Environment variables not set. Using defaults."
    export VSO_NAMESPACE="vault-secrets-operator"
    export APP_NAMESPACE="ccoevaulttest"
    export VAULT_KV_PATH="secret"
    export VAULT_SECRET_PATH="ccoevaulttest/app-secrets"
    export VAULT_POLICY_NAME="ccoevaulttest-policy"
    export APPROLE_PATH="approle"
    export APPROLE_ROLE_NAME="ccoevaulttest-approle"
fi

echo ""
echo "This will delete:"
echo "  - Namespace: ${APP_NAMESPACE} (and all resources within)"
echo "  - Namespace: ${VSO_NAMESPACE} (VSO operator)"
echo "  - Vault AppRole role: ${APPROLE_ROLE_NAME:-ccoevaulttest-approle}"
echo "  - Vault policy: ${VAULT_POLICY_NAME}"
echo "  - Vault secret: ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"
echo ""

read -p "Are you sure you want to continue? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""

# Delete Kubernetes resources
echo "[1/5] Deleting test deployment..."
kubectl delete deployment vault-secret-test -n ${APP_NAMESPACE} 2>/dev/null || echo "  -> Not found"

echo "[2/5] Deleting VSO custom resources..."
kubectl delete vaultstaticsecret --all -n ${APP_NAMESPACE} 2>/dev/null || echo "  -> Not found"
kubectl delete vaultauth --all -n ${APP_NAMESPACE} 2>/dev/null || echo "  -> Not found"
kubectl delete vaultconnection --all -n ${APP_NAMESPACE} 2>/dev/null || echo "  -> Not found"

echo "[3/5] Deleting application namespace '${APP_NAMESPACE}'..."
kubectl delete namespace ${APP_NAMESPACE} --timeout=60s 2>/dev/null || echo "  -> Not found"

echo "[4/5] Uninstalling Vault Secrets Operator..."
helm uninstall vault-secrets-operator -n ${VSO_NAMESPACE} 2>/dev/null || echo "  -> Not found"
kubectl delete namespace ${VSO_NAMESPACE} --timeout=60s 2>/dev/null || echo "  -> Not found"

echo "[5/5] Cleaning up Vault resources..."
if command -v vault &> /dev/null && [ -n "${VAULT_ADDR}" ] && [ -n "${VAULT_TOKEN}" ] && [ "${VAULT_TOKEN}" != "<YOUR_VAULT_ROOT_TOKEN>" ]; then
    echo "  Deleting AppRole role..."
    vault delete auth/${APPROLE_PATH:-approle}/role/${APPROLE_ROLE_NAME:-ccoevaulttest-approle} 2>/dev/null || echo "    -> Not found"

    echo "  Deleting Vault policy..."
    vault policy delete ${VAULT_POLICY_NAME} 2>/dev/null || echo "    -> Not found"

    echo "  Deleting Vault secret..."
    vault kv delete ${VAULT_KV_PATH}/${VAULT_SECRET_PATH} 2>/dev/null || echo "    -> Not found"
    vault kv metadata delete ${VAULT_KV_PATH}/${VAULT_SECRET_PATH} 2>/dev/null || true

    echo ""
    echo "  Note: AppRole auth method and KV engine were NOT disabled"
    echo "        (they might be used by other applications)"
else
    echo "  Skipping Vault cleanup (vault CLI not configured)"
    echo "  To manually clean up Vault, run:"
    echo "    vault delete auth/approle/role/ccoevaulttest-approle"
    echo "    vault policy delete ${VAULT_POLICY_NAME}"
    echo "    vault kv delete ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"
fi

echo ""
echo "============================================"
echo "Cleanup Complete!"
echo "============================================"
echo ""
echo "All demo resources have been removed."
echo "You can now re-run the demo from scratch."
echo ""
