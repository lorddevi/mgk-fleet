#!/usr/bin/env bash
set -euo pipefail

# This script generates the necessary secrets for the Attic cache server.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
SECRETS_DIR="$REPO_ROOT/secrets"

JWT_SECRET_FILE="$SECRETS_DIR/attic-jwt.secret"
CACHE_KEY_FILE="$SECRETS_DIR/attic-cache.key"

# Ensure secrets directory exists
mkdir -p "$SECRETS_DIR"

# Check if files exist and confirm overwrite
if [ -f "$JWT_SECRET_FILE" ] || [ -f "$CACHE_KEY_FILE" ]; then
  echo "Warning: Attic key files already exist in 'secrets/'."
  read -p "Overwrite them? (y/N): " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborting."
    exit 1
  fi
fi

echo "Generating JWT secret..."
openssl rand -base64 64 > "$JWT_SECRET_FILE"

echo "Generating cache keypair..."
attic keygen --private-key-file "$CACHE_KEY_FILE"

PUBLIC_KEY_FILE="${CACHE_KEY_FILE}.pub"

echo ""
echo "✅ Successfully generated secrets:"
echo "  - JWT Secret:       $JWT_SECRET_FILE"
echo "  - Cache Private Key:  $CACHE_KEY_FILE"
echo "  - Cache Public Key:   $PUBLIC_KEY_FILE"
