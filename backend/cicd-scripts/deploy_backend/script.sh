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

BACK_URL="${NEXUS_REPO_URL%/}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar"
curl --fail -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" -o sausage-store.jar "${BACK_URL}"
scp -P "${DEV_PORT:-22}" sausage-store.jar "${DEV_USER_BACK}@${DEV_HOST}:/opt/sausage-store/bin/sausage-store-${VERSION}.jar"
ssh -p "${DEV_PORT:-22}" "${DEV_USER_BACK}@${DEV_HOST}" "ln -sfn /opt/sausage-store/bin/sausage-store-${VERSION}.jar /opt/sausage-store/bin/sausage-store.jar"
ssh -p "${DEV_PORT:-22}" "${DEV_USER_BACK}@${DEV_HOST}" "sudo systemctl restart sausage-backend.service && sudo systemctl is-active --quiet sausage-backend.service"
