#!/bin/bash
set -euo pipefail

BACK_URL="${NEXUS_REPO_URL%/}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar"

# 1. Скачать JAR
curl --fail -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" \
     -o sausage-store.jar \
     "${BACK_URL}"

# 2. Сгенерировать backend.env ИЗ CI
cat > backend.env <<EOF
PSQL_HOST=${PSQL_HOST}
PSQL_PORT=${PSQL_PORT}
PSQL_DBNAME=${PSQL_DBNAME}
PSQL_USER=${PSQL_USER}
PSQL_PASSWORD=${PSQL_PASSWORD}

SPRING_DATASOURCE_URL=jdbc:postgresql://${PSQL_HOST}:${PSQL_PORT}/${PSQL_DBNAME}?sslmode=verify-full
SPRING_DATASOURCE_USERNAME=${PSQL_USER}
SPRING_DATASOURCE_PASSWORD=${PSQL_PASSWORD}

MONGO_HOST=${MONGO_HOST}
MONGO_DATABASE=${MONGO_DATABASE}
SPRING_DATA_MONGODB_URI=mongodb://${MONGO_HOST}:27018/${MONGO_DATABASE}?tls=true

REPORT_PATH=/var/sausage-store/reports
LOG_PATH=/var/sausage-store/logs
EOF

# 3. Залить файлы
scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes -P "${DEV_PORT:-22}" \
  backend/systemd/sausage-backend.service \
  "${DEV_USER_BACK}@${DEV_HOST}:/tmp/sausage-backend.service"

scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes -P "${DEV_PORT:-22}" \
  sausage-store.jar \
  "${DEV_USER_BACK}@${DEV_HOST}:/opt/sausage-store/bin/sausage-store-${VERSION}.jar"

scp -i ~/.ssh/id_ci -o IdentitiesOnly=yes -P "${DEV_PORT:-22}" \
  backend.env \
  "${DEV_USER_BACK}@${DEV_HOST}:/tmp/backend.env"

# 4. На сервере (sudo без пароля!)
ssh -i ~/.ssh/id_ci -o IdentitiesOnly=yes -p "${DEV_PORT:-22}" \
"${DEV_USER_BACK}@${DEV_HOST}" bash <<EOF
sudo mkdir -p /etc/sausage-store
sudo mv /tmp/backend.env /etc/sausage-store/backend.env
sudo chown backend:backend /etc/sausage-store/backend.env
sudo chmod 600 /etc/sausage-store/backend.env

sudo mv /tmp/sausage-backend.service /etc/systemd/system/sausage-backend.service
sudo ln -sfn /opt/sausage-store/bin/sausage-store-${VERSION}.jar /opt/sausage-store/bin/sausage-store.jar

sudo systemctl daemon-reload
sudo systemctl restart sausage-backend.service
sudo systemctl is-active sausage-backend.service
EOF
