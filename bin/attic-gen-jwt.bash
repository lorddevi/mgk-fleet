#!/usr/bin/env bash
set -euo pipefail

# This script generates a JWT secret for the attic server and saves it to the specified host's secrets directory.

if [ -z "${1-}" ]; then
  echo "Usage: $0 <hostname>"
  exit 1
fi

# Get the directory where this script is located and set the repo root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$REPO_ROOT" # Ensure we are in the repository root

HOSTNAME=$1
HOST_DIR="hosts/${HOSTNAME}"
SECRETS_DIR="${HOST_DIR}/secrets/attic"
JWT_FILE="${SECRETS_DIR}/attic-server.jwt"

if [ ! -d "$HOST_DIR" ]; then
  echo "Error: Host directory '${HOST_DIR}' not found."
  exit 1
fi

# Ensure the secrets directory exists
mkdir -p "$SECRETS_DIR"

if [ -f "$JWT_FILE" ]; then
  echo "Warning: '${JWT_FILE}' already exists. Overwrite? (y/N)"
  read -r -n 1 reply
  echo
  if [[ ! "$reply" =~ ^[Yy]$ ]]; then
    echo "Aborting."
    exit 1
  fi
fi

echo "Generating JWT secret for ${HOSTNAME}..."
openssl genrsa -traditional 4096 | base64 -w0 > "$JWT_FILE"

echo "Successfully generated and saved JWT secret to ${JWT_FILE}"
