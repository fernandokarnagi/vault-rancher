#!/bin/bash
# 05-create-vault-auth.sh - Create VaultAuth resource using AppRole
# Prerequisites: VaultConnection must be created, AppRole must be configured in Vault

set -e

echo "============================================"
echo "Step 5: Create VaultAuth Resource (AppRole)"
echo "============================================"

# Check prerequisites
if [ -z "${APP_NAMESPACE}" ]; then
    echo "ERROR: Environment variables not set. Run: source ./00-set-env.sh"
    exit 1
fi

# AppRole settings
APPROLE_PATH="approle"
VAULT_AUTH_NAME="vault-auth"

echo ""
echo "Creating VaultAuth in namespace: ${APP_NAMESPACE}"
echo "Auth Method: AppRole"
echo ""

# Verify AppRole secret exists
echo "[1/3] Verifying AppRole credentials secret exists..."
kubectl get secret vault-approle-creds -n ${APP_NAMESPACE} || {
    echo "ERROR: Secret 'vault-approle-creds' not found."
    echo "Run ./02-setup-vault-approle-auth.sh first"
    exit 1
}
echo ""

# Get the role_id from the secret
ROLE_ID=$(kubectl get secret vault-approle-creds -n ${APP_NAMESPACE} -o jsonpath='{.data.role_id}' | base64 -d)
echo "Using Role ID: ${ROLE_ID}"
echo ""

# Create VaultAuth with AppRole
echo "[2/3] Creating VaultAuth '${VAULT_AUTH_NAME}'..."
cat <<EOF | kubectl apply -f -
apiVersion: secrets.hashicorp.com/v1beta1
kind: VaultAuth
metadata:
  name: ${VAULT_AUTH_NAME}
  namespace: ${APP_NAMESPACE}
spec:
  vaultConnectionRef: ${VAULT_CONNECTION_NAME}
  method: appRole
  mount: ${APPROLE_PATH}
  appRole:
    roleId: "${ROLE_ID}"
    secretRef: "vault-approle-creds"
EOF
echo ""

# Verify creation
echo "[3/3] Verifying VaultAuth..."
kubectl get vaultauth -n ${APP_NAMESPACE}
echo ""
echo "VaultAuth Details:"
kubectl describe vaultauth ${VAULT_AUTH_NAME} -n ${APP_NAMESPACE}

echo ""
echo "============================================"
echo "VaultAuth Created!"
echo "============================================"
echo ""
echo "Resource: VaultAuth/${VAULT_AUTH_NAME}"
echo "Namespace: ${APP_NAMESPACE}"
echo "Method: AppRole"
echo "Mount: ${APPROLE_PATH}"
echo ""
echo "Next step: Run ./06-create-vault-static-secret.sh"
echo ""
