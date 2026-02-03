#!/bin/bash
# make-executable.sh - Make all scripts executable
# Run this first: bash make-executable.sh

chmod +x 00-set-env.sh
chmod +x 01-setup-vault-kv2.sh
chmod +x 02-setup-vault-approle-auth.sh
chmod +x 03-install-vso.sh
chmod +x 04-create-vault-connection.sh
chmod +x 05-create-vault-auth.sh
chmod +x 06-create-vault-static-secret.sh
chmod +x 07-deploy-test-app.sh
chmod +x 08-verify.sh
chmod +x 99-cleanup.sh

echo "All scripts are now executable!"
echo ""
echo "Next steps:"
echo "  1. Edit 00-set-env.sh to set your VAULT_TOKEN"
echo "  2. Run: source ./00-set-env.sh"
echo "  3. Run scripts 01 through 08 in order"
echo ""
