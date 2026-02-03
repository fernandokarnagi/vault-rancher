#!/bin/bash
# 08-verify.sh - Verify the complete setup
# Prerequisites: All previous scripts must have been run

set -e

echo "============================================"
echo "Step 8: Verify Complete Setup"
echo "============================================"

# Check prerequisites
if [ -z "${APP_NAMESPACE}" ]; then
    echo "ERROR: Environment variables not set. Run: source ./00-set-env.sh"
    exit 1
fi

echo ""

# Check VSO Operator
echo "[1/8] Checking Vault Secrets Operator..."
echo "VSO Pods in ${VSO_NAMESPACE}:"
kubectl get pods -n ${VSO_NAMESPACE}
echo ""

# Check VaultConnection
echo "[2/8] Checking VaultConnection..."
kubectl get vaultconnection -n ${APP_NAMESPACE}
echo ""
echo "VaultConnection Status:"
kubectl get vaultconnection ${VAULT_CONNECTION_NAME} -n ${APP_NAMESPACE} -o jsonpath='{.status}' 2>/dev/null | jq . 2>/dev/null || \
    kubectl get vaultconnection ${VAULT_CONNECTION_NAME} -n ${APP_NAMESPACE} -o yaml | grep -A 10 "status:" || \
    echo "  -> No status available yet"
echo ""

# Check VaultAuth
echo "[3/8] Checking VaultAuth..."
kubectl get vaultauth -n ${APP_NAMESPACE}
echo ""
echo "VaultAuth Status:"
kubectl get vaultauth ${VAULT_AUTH_NAME} -n ${APP_NAMESPACE} -o jsonpath='{.status}' 2>/dev/null | jq . 2>/dev/null || \
    kubectl get vaultauth ${VAULT_AUTH_NAME} -n ${APP_NAMESPACE} -o yaml | grep -A 10 "status:" || \
    echo "  -> No status available yet"
echo ""

# Check VaultStaticSecret
echo "[4/8] Checking VaultStaticSecret..."
kubectl get vaultstaticsecret -n ${APP_NAMESPACE}
echo ""
echo "VaultStaticSecret Status:"
kubectl get vaultstaticsecret ${VAULT_STATIC_SECRET_NAME} -n ${APP_NAMESPACE} -o jsonpath='{.status}' 2>/dev/null | jq . 2>/dev/null || \
    kubectl get vaultstaticsecret ${VAULT_STATIC_SECRET_NAME} -n ${APP_NAMESPACE} -o yaml | grep -A 15 "status:" || \
    echo "  -> No status available yet"
echo ""

# Check synced Kubernetes Secret
echo "[5/8] Checking synced Kubernetes Secret..."
kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} 2>/dev/null && {
    echo ""
    echo "Secret Keys:"
    kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} -o json | jq -r '.data | keys[]' 2>/dev/null || \
    kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} -o yaml | grep -A 10 "data:"
    echo ""
    echo "Decode a secret value (username):"
    kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} -o jsonpath='{.data.username}' | base64 -d
    echo ""
} || echo "  -> Secret not found"
echo ""

# Check Test Application
echo "[6/8] Checking Test Application..."
kubectl get deployment vault-secret-test -n ${APP_NAMESPACE} 2>/dev/null || echo "  -> Deployment not found"
echo ""
kubectl get pods -n ${APP_NAMESPACE} -l app=vault-secret-test 2>/dev/null || echo "  -> No pods found"
echo ""

# Check Pod Logs
echo "[7/8] Checking Pod Logs..."
POD_NAME=$(kubectl get pod -n ${APP_NAMESPACE} -l app=vault-secret-test -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -n "${POD_NAME}" ]; then
    echo "Logs from ${POD_NAME}:"
    echo "----------------------------------------"
    kubectl logs -n ${APP_NAMESPACE} ${POD_NAME} --tail=50 2>/dev/null || echo "  -> Could not get logs"
    echo "----------------------------------------"
else
    echo "  -> No test pod found"
fi
echo ""

# Check Vault Configuration (if vault CLI available)
echo "[8/8] Checking Vault Configuration..."
if command -v vault &> /dev/null && [ -n "${VAULT_ADDR}" ] && [ -n "${VAULT_TOKEN}" ]; then
    echo "Vault KV Secret:"
    vault kv get ${VAULT_KV_PATH}/${VAULT_SECRET_PATH} 2>/dev/null || echo "  -> Could not read Vault secret"
    echo ""
    echo "Vault Kubernetes Auth Role:"
    vault read auth/${VAULT_AUTH_PATH}/role/${VAULT_ROLE_NAME} 2>/dev/null || echo "  -> Could not read role"
else
    echo "  -> Vault CLI not available or not configured"
fi

echo ""
echo "============================================"
echo "Verification Complete!"
echo "============================================"
echo ""
echo "Summary of Resources:"
echo "  Namespace (VSO):      ${VSO_NAMESPACE}"
echo "  Namespace (App):      ${APP_NAMESPACE}"
echo "  VaultConnection:      ${VAULT_CONNECTION_NAME}"
echo "  VaultAuth:            ${VAULT_AUTH_NAME}"
echo "  VaultStaticSecret:    ${VAULT_STATIC_SECRET_NAME}"
echo "  K8s Secret:           ${K8S_SECRET_NAME}"
echo "  Test Deployment:      vault-secret-test"
echo ""
echo "Useful Commands:"
echo "  # View VSO controller logs"
echo "  kubectl logs -n ${VSO_NAMESPACE} -l app.kubernetes.io/name=vault-secrets-operator -f"
echo ""
echo "  # View all VSO resources"
echo "  kubectl get vaultconnection,vaultauth,vaultstaticsecret -n ${APP_NAMESPACE}"
echo ""
echo "  # Exec into test pod"
echo "  kubectl exec -it -n ${APP_NAMESPACE} \$(kubectl get pod -n ${APP_NAMESPACE} -l app=vault-secret-test -o jsonpath='{.items[0].metadata.name}') -- /bin/sh"
echo ""
echo "  # View secret values"
echo "  kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} -o jsonpath='{.data.username}' | base64 -d"
echo ""
