#!/bin/bash
set -euo pipefail

BACK_URL="${NEXUS_REPO_URL%/}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar"

echo "=== BACK DEBUG: who am I ==="
whoami
hostname

echo "=== BACK DEBUG: keys ==="
ls -l ~/.ssh
ssh-keygen -lf ~/.ssh/id_ci || echo "NO_PRIVATE_KEY"
echo "=== BACK DEBUG: pubkey from private ==="
ssh-keygen -y -f ~/.ssh/id_ci || echo "CANNOT_DERIVE_PUB"

echo "=== BACK DEBUG: try ssh with key as backend ==="
ssh -vvv -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -p "${DEV_PORT:-22}" \
    "${DEV_USER_BACK}@${DEV_HOST}" \
    "echo BACK_SSH_OK" || echo "BACK_SSH_FAILED"

echo "=== BACK: download jar from Nexus ==="
curl --fail -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" -o sausage-store.jar "${BACK_URL}"

echo "=== BACK: upload jar to server ==="
scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -P "${DEV_PORT:-22}" \
    sausage-store.jar \
    "${DEV_USER_BACK}@${DEV_HOST}:/opt/sausage-store/bin/sausage-store-${VERSION}.jar"

echo "=== BACK: update symlink and restart ==="
ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -p "${DEV_PORT:-22}" \
    "${DEV_USER_BACK}@${DEV_HOST}" \
    "ln -sfn /opt/sausage-store/bin/sausage-store-${VERSION}.jar /opt/sausage-store/bin/sausage-store.jar"

ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -p "${DEV_PORT:-22}" \
    "${DEV_USER_BACK}@${DEV_HOST}" \
    "sudo systemctl restart sausage-backend.service && sudo systemctl is-active --quiet sausage-backend.service"
