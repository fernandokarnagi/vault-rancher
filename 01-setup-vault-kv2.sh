#!/bin/bash
# 01-setup-vault-kv2.sh - Enable KV2 engine and create sample secrets
# Prerequisites: VAULT_ADDR and VAULT_TOKEN must be set

set -e

echo "============================================"
echo "Step 1: Setup Vault KV2 Engine"
echo "============================================"

# Check prerequisites
if [ -z "${VAULT_ADDR}" ]; then
    echo "ERROR: VAULT_ADDR is not set. Run: source ./00-set-env.sh"
    exit 1
fi

if [ -z "${VAULT_TOKEN}" ] || [ "${VAULT_TOKEN}" == "<YOUR_VAULT_ROOT_TOKEN>" ]; then
    echo "ERROR: VAULT_TOKEN is not set or is placeholder. Set your actual token."
    exit 1
fi

echo ""
echo "Connecting to Vault at: ${VAULT_ADDR}"
echo ""

# Check Vault connectivity
echo "[1/4] Checking Vault connectivity..."
vault status || { echo "ERROR: Cannot connect to Vault"; exit 1; }
echo ""

# Enable KV v2 secrets engine (if not already enabled)
echo "[2/4] Enabling KV v2 secrets engine at '${VAULT_KV_PATH}/'..."
vault secrets enable -path=${VAULT_KV_PATH} -version=2 kv 2>/dev/null || \
    echo "  -> KV engine already enabled at '${VAULT_KV_PATH}/' (this is OK)"
echo ""

# Create sample secrets for testing
echo "[3/4] Creating sample secrets at '${VAULT_KV_PATH}/${VAULT_SECRET_PATH}'..."
vault kv put ${VAULT_KV_PATH}/${VAULT_SECRET_PATH} \
    username="app-user" \
    password="SuperSecretPassword123!" \
    database_host="db.example.com" \
    database_port="5432" \
    api_key="sk-1234567890abcdef"

echo ""

# Verify secrets were created
echo "[4/4] Verifying secrets..."
vault kv get ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}

echo ""
echo "============================================"
echo "KV2 Setup Complete!"
echo "============================================"
echo ""
echo "Secrets created at: ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"
echo ""
echo "Next step: Run ./02-setup-vault-k8s-auth.sh"
echo ""
