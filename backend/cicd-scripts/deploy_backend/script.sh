#!/bin/bash
set -euo pipefail

BACK_URL="${NEXUS_REPO_URL%/}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar"

curl --fail -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" \
  -o sausage-store.jar "${BACK_URL}"

scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
  sausage-store.jar \
  backend@${DEV_HOST}:/opt/sausage-store/bin/sausage-store-${VERSION}.jar

ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
  backend@${DEV_HOST} \
  "sudo ln -sfn /opt/sausage-store/bin/sausage-store-${VERSION}.jar /opt/sausage-store/bin/sausage-store.jar"

scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
  backend/env/backend.env \
  backend@${DEV_HOST}:/tmp/backend.env

ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
  backend@${DEV_HOST} \
  "sudo mv /tmp/backend.env /etc/sausage-store/backend.env"

ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
  backend@${DEV_HOST} \
  "sudo systemctl daemon-reload && sudo systemctl restart sausage-backend.service && sudo systemctl is-active --quiet sausage-backend.service"
