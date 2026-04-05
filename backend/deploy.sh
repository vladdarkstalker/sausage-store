#!/bin/bash
set -xe

docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
docker network create sausage_network || true
docker rm -f sausage-backend || true
docker rm -f mongo || true

docker run -d \
  --name mongo \
  --network sausage_network \
  -p 27017:27017 \
  mongo:6


docker run -d \
  --name sausage-backend \
  -p 8080:8080 \
  --network sausage_network \
  -e SPRING_CLOUD_VAULT_HOST=vault \
  -e SPRING_CLOUD_VAULT_PORT=8200 \
  -e SPRING_CLOUD_VAULT_ENABLED=true \
  -e VAULT_TOKEN="${VAULT_TOKEN}" \
  -e SPRING_DATA_MONGODB_URI="mongodb://mongo:27017/sausage-db" \
  -e SPRING_DATASOURCE_URL="jdbc:postgresql://${PSQL_HOST}:${PSQL_PORT}/${PSQL_DBNAME}" \
  -e SPRING_DATASOURCE_USERNAME="${PSQL_USER}" \
  -e SPRING_DATASOURCE_PASSWORD="${PSQL_PASSWORD}" \
  -e REPORT_PATH="/tmp/reports" \
  -e LOG_PATH="/tmp/logs" \
  ${CI_REGISTRY_IMAGE}/sausage-backend:${VERSION}
