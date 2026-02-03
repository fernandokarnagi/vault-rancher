#!/bin/bash
# 02-setup-vault-approle-auth.sh - Setup AppRole authentication in Vault
# AppRole is recommended when Vault runs external to the Kubernetes cluster

set -e

echo "============================================"
echo "Step 2: Setup Vault AppRole Authentication"
echo "============================================"

# Check prerequisites
if [ -z "${VAULT_ADDR}" ]; then
    echo "ERROR: VAULT_ADDR is not set. Run: source ./00-set-env.sh"
    exit 1
fi

if [ -z "${VAULT_TOKEN}" ] || [ "${VAULT_TOKEN}" == "<YOUR_VAULT_ROOT_TOKEN>" ]; then
    echo "ERROR: VAULT_TOKEN is not set or is placeholder."
    exit 1
fi

echo ""
echo "Connecting to Vault at: ${VAULT_ADDR}"
echo ""

# Define AppRole variables
APPROLE_PATH="approle"
APPROLE_ROLE_NAME="ccoevaulttest-approle"

# Export for use in other scripts
export APPROLE_PATH
export APPROLE_ROLE_NAME

# Enable AppRole auth method
echo "[1/6] Enabling AppRole auth method..."
vault auth enable -path=${APPROLE_PATH} approle 2>/dev/null || \
    echo "  -> AppRole already enabled (this is OK)"
echo ""

# Create Vault policy for the application
echo "[2/6] Creating Vault policy '${VAULT_POLICY_NAME}'..."
vault policy write ${VAULT_POLICY_NAME} - <<EOF
# Policy for ccoevaulttest application
# Allows read access to secrets under secret/data/ccoevaulttest/*

path "${VAULT_KV_PATH}/data/${VAULT_SECRET_PATH}" {
  capabilities = ["read"]
}

path "${VAULT_KV_PATH}/metadata/${VAULT_SECRET_PATH}" {
  capabilities = ["read", "list"]
}
EOF
echo ""

# Create AppRole role
echo "[3/6] Creating AppRole role '${APPROLE_ROLE_NAME}'..."
vault write auth/${APPROLE_PATH}/role/${APPROLE_ROLE_NAME} \
    token_policies="${VAULT_POLICY_NAME}" \
    token_ttl=1h \
    token_max_ttl=4h \
    secret_id_ttl=0 \
    secret_id_num_uses=0
echo ""

# Get Role ID
echo "[4/6] Getting Role ID..."
ROLE_ID=$(vault read -field=role_id auth/${APPROLE_PATH}/role/${APPROLE_ROLE_NAME}/role-id)
echo "  Role ID: ${ROLE_ID}"
echo ""

# Generate Secret ID
echo "[5/6] Generating Secret ID..."
SECRET_ID=$(vault write -field=secret_id -f auth/${APPROLE_PATH}/role/${APPROLE_ROLE_NAME}/secret-id)
echo "  Secret ID: ${SECRET_ID:0:20}... (truncated)"
echo ""

# Create namespace if not exists
kubectl create namespace ${APP_NAMESPACE} 2>/dev/null || true

# Create Kubernetes secret with AppRole credentials
# Note: VSO expects the secret_id in a key named "id"
echo "[6/6] Creating Kubernetes secret with AppRole credentials..."
kubectl delete secret vault-approle-creds -n ${APP_NAMESPACE} 2>/dev/null || true
kubectl create secret generic vault-approle-creds \
    --namespace=${APP_NAMESPACE} \
    --from-literal=role_id="${ROLE_ID}" \
    --from-literal=id="${SECRET_ID}"

echo ""
echo "============================================"
echo "AppRole Authentication Setup Complete!"
echo "============================================"
echo ""
echo "Configuration:"
echo "  - Auth Path:     auth/${APPROLE_PATH}"
echo "  - Role Name:     ${APPROLE_ROLE_NAME}"
echo "  - Policy:        ${VAULT_POLICY_NAME}"
echo "  - K8s Secret:    vault-approle-creds (in ${APP_NAMESPACE})"
echo ""
echo "Next step: Run ./03-install-vso.sh"
echo ""
