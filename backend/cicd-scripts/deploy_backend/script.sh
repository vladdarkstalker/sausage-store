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

ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes backend@${DEV_HOST} sudo bash -s <<EOF
set -e

mkdir -p /etc/sausage-store

cat > /etc/sausage-store/backend.env <<EOT
JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

REPORT_PATH=/var/sausage-store/reports
LOG_PATH=/var/sausage-store/logs

PSQL_USER=${PSQL_USER}
PSQL_PASSWORD=${PSQL_PASSWORD}
PSQL_HOST=${PSQL_HOST}
PSQL_DBNAME=${PSQL_DBNAME}
PSQL_PORT=${PSQL_PORT}

SPRING_DATASOURCE_URL=jdbc:postgresql://${PSQL_HOST}:${PSQL_PORT}/${PSQL_DBNAME}?ssl=true
SPRING_DATASOURCE_USERNAME=${PSQL_USER}
SPRING_DATASOURCE_PASSWORD=${PSQL_PASSWORD}

MONGO_USER=${MONGO_USER}
MONGO_PASSWORD=${MONGO_PASSWORD}
MONGO_HOST=${MONGO_HOST}
MONGO_DATABASE=${MONGO_DATABASE}

SPRING_DATA_MONGODB_URI="mongodb://${MONGO_USER}:${MONGO_PASSWORD}@${MONGO_HOST}:27018/${MONGO_DATABASE}?replicaSet=rs01&authSource=std-ext-023-27&tls=true"

EOT

chmod 600 /etc/sausage-store/backend.env
chown root:root /etc/sausage-store/backend.env
EOF

scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -P "${DEV_PORT:-22}" \
    backend/systemd/sausage-backend.service \
    "${DEV_USER_BACK}@${DEV_HOST}:/tmp/sausage-backend.service"

ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -p "${DEV_PORT:-22}" \
    "${DEV_USER_BACK}@${DEV_HOST}" \
    "sudo mv /tmp/sausage-backend.service /etc/systemd/system/sausage-backend.service"


ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes \
    -p "${DEV_PORT:-22}" \
    "${DEV_USER_BACK}@${DEV_HOST}" \
    "sudo systemctl daemon-reload && sudo systemctl restart sausage-backend.service && sudo systemctl is-active --quiet sausage-backend.service"
