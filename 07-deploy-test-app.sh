#!/bin/bash
# 07-deploy-test-app.sh - Deploy test application that consumes Vault secrets
# Prerequisites: VaultStaticSecret must be created and syncing

set -e

echo "============================================"
echo "Step 7: Deploy Test Application"
echo "============================================"

# Check prerequisites
if [ -z "${APP_NAMESPACE}" ]; then
    echo "ERROR: Environment variables not set. Run: source ./00-set-env.sh"
    exit 1
fi

echo ""
echo "Deploying test application in namespace: ${APP_NAMESPACE}"
echo "Using secret: ${K8S_SECRET_NAME}"
echo ""

# Verify secret exists
echo "[1/3] Verifying K8s Secret '${K8S_SECRET_NAME}' exists..."
kubectl get secret ${K8S_SECRET_NAME} -n ${APP_NAMESPACE} || {
    echo "WARNING: Secret not found. The deployment will wait for it."
    echo "Make sure VaultStaticSecret is syncing properly."
}
echo ""

# Deploy test application
echo "[2/3] Deploying test application..."
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: vault-secret-test
  namespace: ${APP_NAMESPACE}
  labels:
    app: vault-secret-test
spec:
  replicas: 1
  selector:
    matchLabels:
      app: vault-secret-test
  template:
    metadata:
      labels:
        app: vault-secret-test
    spec:
      # Use the same ServiceAccount that has Vault access
      serviceAccountName: ${SERVICE_ACCOUNT_NAME}

      containers:
      - name: app
        image: busybox:latest
        command:
          - /bin/sh
          - -c
          - |
            echo "============================================"
            echo "Vault Secret Test Application"
            echo "============================================"
            echo ""
            echo "This pod demonstrates consuming secrets from Vault"
            echo "via the Vault Secrets Operator (VSO)."
            echo ""
            echo "Secrets are NOT hardcoded - they come from Vault!"
            echo ""
            echo "--- Environment Variables (from secret) ---"
            echo "USERNAME: \${USERNAME}"
            echo "DATABASE_HOST: \${DATABASE_HOST}"
            echo "DATABASE_PORT: \${DATABASE_PORT}"
            echo "PASSWORD: [REDACTED]"
            echo "API_KEY: [REDACTED]"
            echo ""
            echo "--- Mounted Secret Files ---"
            echo "Contents of /etc/secrets:"
            ls -la /etc/secrets/ 2>/dev/null || echo "  No files mounted"
            echo ""
            if [ -f /etc/secrets/username ]; then
              echo "username file content: \$(cat /etc/secrets/username)"
            fi
            if [ -f /etc/secrets/database_host ]; then
              echo "database_host file content: \$(cat /etc/secrets/database_host)"
            fi
            echo ""
            echo "============================================"
            echo "Secrets successfully loaded from Vault!"
            echo "============================================"
            echo ""
            echo "Sleeping indefinitely to keep pod running..."
            sleep infinity

        # Method 1: Secrets as Environment Variables
        env:
          - name: USERNAME
            valueFrom:
              secretKeyRef:
                name: ${K8S_SECRET_NAME}
                key: username
          - name: PASSWORD
            valueFrom:
              secretKeyRef:
                name: ${K8S_SECRET_NAME}
                key: password
          - name: DATABASE_HOST
            valueFrom:
              secretKeyRef:
                name: ${K8S_SECRET_NAME}
                key: database_host
          - name: DATABASE_PORT
            valueFrom:
              secretKeyRef:
                name: ${K8S_SECRET_NAME}
                key: database_port
          - name: API_KEY
            valueFrom:
              secretKeyRef:
                name: ${K8S_SECRET_NAME}
                key: api_key

        # Method 2: Secrets as Volume Mounts
        volumeMounts:
          - name: secrets-volume
            mountPath: /etc/secrets
            readOnly: true

        resources:
          limits:
            memory: "64Mi"
            cpu: "100m"
          requests:
            memory: "32Mi"
            cpu: "50m"

      volumes:
        - name: secrets-volume
          secret:
            secretName: ${K8S_SECRET_NAME}

      # Restart policy
      restartPolicy: Always
EOF

echo ""

# Wait for deployment
echo "[3/3] Waiting for deployment to be ready..."
kubectl rollout status deployment/vault-secret-test -n ${APP_NAMESPACE} --timeout=120s || {
    echo "WARNING: Deployment not ready. Check pod status."
}

echo ""
echo "Deployment Status:"
kubectl get deployment vault-secret-test -n ${APP_NAMESPACE}
echo ""
echo "Pod Status:"
kubectl get pods -n ${APP_NAMESPACE} -l app=vault-secret-test

echo ""
echo "============================================"
echo "Test Application Deployed!"
echo "============================================"
echo ""
echo "The test application demonstrates two ways to consume secrets:"
echo "  1. Environment Variables (USERNAME, PASSWORD, etc.)"
echo "  2. Volume Mounts (/etc/secrets/)"
echo ""
echo "View pod logs:"
echo "  kubectl logs -n ${APP_NAMESPACE} -l app=vault-secret-test"
echo ""
echo "Exec into pod:"
echo "  kubectl exec -it -n ${APP_NAMESPACE} \$(kubectl get pod -n ${APP_NAMESPACE} -l app=vault-secret-test -o jsonpath='{.items[0].metadata.name}') -- /bin/sh"
echo ""
echo "Next step: Run ./08-verify.sh"
echo ""
