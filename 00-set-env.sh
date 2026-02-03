#!/bin/bash
# 00-set-env.sh - Set environment variables for Vault and Kubernetes
# Usage: source ./00-set-env.sh

#############################################
# MODIFY THESE VALUES FOR YOUR ENVIRONMENT
#############################################

# Vault Configuration
export VAULT_ADDR="http://xx.xx.xx.xx:8200"
export VAULT_TOKEN="xxx"  # Replace with your actual token

# Kubernetes Configuration (Rancher)
export RANCHER_URL="https://xx.xx.xx.xx"
export CLUSTER_ID="xxxxxxx"
export K8S_API_URL="${RANCHER_URL}/k8s/clusters/${CLUSTER_ID}"

# Namespaces
export VSO_NAMESPACE="vault-secrets-operator"
export APP_NAMESPACE="ccoevaulttest"

# Vault paths and names
export VAULT_KV_PATH="secret"
export VAULT_SECRET_PATH="ccoevaulttest/app-secrets"
export VAULT_AUTH_PATH="kubernetes"
export VAULT_ROLE_NAME="ccoevaulttest-role"
export VAULT_POLICY_NAME="ccoevaulttest-policy"

# Kubernetes resource names
export SERVICE_ACCOUNT_NAME="vault-auth-sa"
export VAULT_CONNECTION_NAME="vault-connection"
export VAULT_AUTH_NAME="vault-auth"
export VAULT_STATIC_SECRET_NAME="app-secret"
export K8S_SECRET_NAME="app-secret"

#############################################
# Display Configuration
#############################################

echo "============================================"
echo "Environment Variables Set"
echo "============================================"
echo "VAULT_ADDR:           ${VAULT_ADDR}"
echo "VAULT_TOKEN:          ${VAULT_TOKEN:0:10}... (truncated)"
echo "K8S_API_URL:          ${K8S_API_URL}"
echo "VSO_NAMESPACE:        ${VSO_NAMESPACE}"
echo "APP_NAMESPACE:        ${APP_NAMESPACE}"
echo "VAULT_KV_PATH:        ${VAULT_KV_PATH}"
echo "VAULT_SECRET_PATH:    ${VAULT_SECRET_PATH}"
echo "VAULT_AUTH_PATH:      ${VAULT_AUTH_PATH}"
echo "VAULT_ROLE_NAME:      ${VAULT_ROLE_NAME}"
echo "============================================"
echo ""
echo "NOTE: Make sure to replace <YOUR_VAULT_ROOT_TOKEN> with your actual Vault token"
echo ""
