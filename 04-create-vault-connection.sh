#!/bin/bash
# 04-create-vault-connection.sh - Create VaultConnection resource
# Prerequisites: VSO must be installed

set -e

echo "============================================"
echo "Step 4: Create VaultConnection Resource"
echo "============================================"

# Check prerequisites
if [ -z "${APP_NAMESPACE}" ]; then
    echo "ERROR: Environment variables not set. Run: source ./00-set-env.sh"
    exit 1
fi

echo ""
echo "Creating VaultConnection in namespace: ${APP_NAMESPACE}"
echo "Vault Address: ${VAULT_ADDR}"
echo ""

# Ensure namespace exists
echo "[1/3] Ensuring namespace '${APP_NAMESPACE}' exists..."
kubectl create namespace ${APP_NAMESPACE} 2>/dev/null || \
    echo "  -> Namespace '${APP_NAMESPACE}' already exists (this is OK)"
echo ""

# Create VaultConnection
echo "[2/3] Creating VaultConnection '${VAULT_CONNECTION_NAME}'..."
cat <<EOF | kubectl apply -f -
apiVersion: secrets.hashicorp.com/v1beta1
kind: VaultConnection
metadata:
  name: ${VAULT_CONNECTION_NAME}
  namespace: ${APP_NAMESPACE}
spec:
  # Vault server address
  address: ${VAULT_ADDR}

  # Skip TLS verification (set to false in production with proper certs)
  skipTLSVerify: true

  # Optional: headers to include with every request
  # headers:
  #   X-Custom-Header: value
EOF

echo ""

# Verify creation
echo "[3/3] Verifying VaultConnection..."
kubectl get vaultconnection -n ${APP_NAMESPACE}
echo ""
kubectl describe vaultconnection ${VAULT_CONNECTION_NAME} -n ${APP_NAMESPACE}

echo ""
echo "============================================"
echo "VaultConnection Created!"
echo "============================================"
echo ""
echo "Resource: VaultConnection/${VAULT_CONNECTION_NAME}"
echo "Namespace: ${APP_NAMESPACE}"
echo "Vault Address: ${VAULT_ADDR}"
echo ""
echo "Next step: Run ./05-create-vault-auth.sh"
echo ""
