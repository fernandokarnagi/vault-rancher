#!/bin/bash
# 06-create-vault-static-secret.sh - Create VaultStaticSecret resource
# Prerequisites: VaultAuth must be created, secrets must exist in Vault

set -e

echo "============================================"
echo "Step 6: Create VaultStaticSecret Resource"
echo "============================================"

# Check prerequisites
if [ -z "${APP_NAMESPACE}" ]; then
    echo "ERROR: Environment variables not set. Run: source ./00-set-env.sh"
    exit 1
fi

echo ""
echo "Creating VaultStaticSecret in namespace: ${APP_NAMESPACE}"
echo "Vault Path: ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"
echo "K8s Secret Name: ${K8S_SECRET_NAME}"
echo ""

# Verify VaultAuth exists
echo "[1/3] Verifying VaultAuth '${VAULT_AUTH_NAME}' exists..."
kubectl get vaultauth ${VAULT_AUTH_NAME} -n ${APP_NAMESPACE} || {
    echo "ERROR: VaultAuth not found. Run ./05-create-vault-auth.sh first"
    exit 1
}
echo ""

# Create VaultStaticSecret
echo "[2/3] Creating VaultStaticSecret '${VAULT_STATIC_SECRET_NAME}'..."
cat <<EOF | kubectl apply -f -
apiVersion: secrets.hashicorp.com/v1beta1
kind: VaultStaticSecret
metadata:
  name: ${VAULT_STATIC_SECRET_NAME}
  namespace: ${APP_NAMESPACE}
spec:
  # Reference to VaultAuth for authentication
  vaultAuthRef: ${VAULT_AUTH_NAME}

  # Type of Vault secrets engine
  type: kv-v2

  # Mount path of the KV engine in Vault
  mount: ${VAULT_KV_PATH}

  # Path to the secret within the mount
  path: ${VAULT_SECRET_PATH}

  # Destination Kubernetes Secret configuration
  destination:
    # Name of the K8s Secret to create/update
    name: ${K8S_SECRET_NAME}

    # Create the secret if it doesn't exist
    create: true

    # Type of Kubernetes Secret
    type: Opaque

    # Optional: Labels to add to the created Secret
    labels:
      app: ccoevaulttest
      managed-by: vault-secrets-operator

    # Optional: Annotations to add to the created Secret
    annotations:
      source: vault
      vault-path: "${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"

  # Refresh interval for syncing secrets (how often to check Vault)
  refreshAfter: 30s

  # Optional: Transform secret data
  # transformation:
  #   excludes:
  #     - unwanted_field
  #   templates:
  #     connection_string:
  #       text: "postgresql://{{.username}}:{{.password}}@{{.database_host}}:{{.database_port}}/mydb"
EOF

echo ""

# Wait for secret to be synced
echo "Waiting for secret to be synced (10 seconds)..."
sleep 10

# Verify creation
echo "[3/3] Verifying VaultStaticSecret and synced K8s Secret..."
echo ""
echo "VaultStaticSecret Status:"
kubectl get vaultstaticsecret -n ${APP_NAMESPACE}
echo ""
echo "VaultStaticSecret Details:"
kubectl describe vaultstaticsecret ${VAULT_STATIC_SECRET_NAME} -n ${APP_NAMESPACE}
echo ""
echo "Synced Kubernetes Secret:"
kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} 2>/dev/null && {
    echo ""
    echo "Secret Data Keys:"
    kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} -o jsonpath='{.data}' | jq -r 'keys[]' 2>/dev/null || \
    kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} -o yaml | grep -A 20 "data:"
} || echo "  -> Secret not yet created (check VaultStaticSecret status)"

echo ""
echo "============================================"
echo "VaultStaticSecret Created!"
echo "============================================"
echo ""
echo "Resource: VaultStaticSecret/${VAULT_STATIC_SECRET_NAME}"
echo "Namespace: ${APP_NAMESPACE}"
echo "Vault Path: ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"
echo "K8s Secret: ${K8S_SECRET_NAME}"
echo "Refresh Interval: 30s"
echo ""
echo "The VSO controller will:"
echo "  1. Authenticate with Vault using ${SERVICE_ACCOUNT_NAME}"
echo "  2. Read secrets from ${VAULT_KV_PATH}/${VAULT_SECRET_PATH}"
echo "  3. Create/update K8s Secret '${K8S_SECRET_NAME}'"
echo "  4. Refresh every 30 seconds"
echo ""
echo "Next step: Run ./07-deploy-test-app.sh"
echo ""
