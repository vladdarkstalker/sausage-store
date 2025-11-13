#!/bin/bash

echo "===== DEBUG: who am I ====="
whoami
hostname

echo "===== DEBUG: what ssh key exists ====="
ls -l ~/.ssh

echo "===== DEBUG: show private key fingerprint ====="
ssh-keygen -lf ~/.ssh/id_ci || echo "private key unreadable"

echo "===== DEBUG: public key derived from private ====="
ssh-keygen -y -f ~/.ssh/id_ci || echo "cannot derive pubkey"

echo "===== DEBUG: test raw ssh connection (no command) ====="
ssh -vvv -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -p "${DEV_PORT:-22}" \
    "${DEV_USER_FRONT}@${DEV_HOST}" \
    "echo 'SSH_CONNECTED_SUCCESSFULLY'" || echo "SSH_DIRECT_FAILED"

echo "===== END DEBUG ====="

FRONT_URL="${NEXUS_REPO_URL%/}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/frontend-${VERSION}.tar.gz"
ssh -p "${DEV_PORT:-22}" "${DEV_USER_FRONT}@${DEV_HOST}" bash -s -- "${FRONT_URL}" "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" "${VERSION}" <<'REMOTE'
      set -e
      URL="$1"
      CREDS="$2"
      VER="$3"
      mkdir -p "/var/www-data/releases/${VER}"
      curl --fail -u "${CREDS}" -o "/var/www-data/releases/${VER}/frontend.tar.gz" "${URL}"
      tar xzf "/var/www-data/releases/${VER}/frontend.tar.gz" -C "/var/www-data/releases/${VER}"
      rm -f "/var/www-data/releases/${VER}/frontend.tar.gz"
      ln -sfn "/var/www-data/releases/${VER}/dist/frontend" "/var/www-data/dist/frontend"
      find /var/www-data/releases -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' \
        | sort -nr | tail -n +6 | cut -d' ' -f2- | xargs -r rm -rf
REMOTE
