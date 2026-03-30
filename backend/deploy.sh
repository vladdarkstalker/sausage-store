#! /bin/bash
set -xe
docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
docker network create -d bridge sausage_network || true
docker rm -f sausage-backend || true

echo "MONGO_USER=$MONGO_USER"
echo "MONGO_HOST=$MONGO_HOST"
echo "MONGO_DATABASE=$MONGO_DATABASE"

SPRING_DATA_MONGODB_URI="mongodb://${MONGO_USER}:${MONGO_PASSWORD}@${MONGO_HOST}:27018/${MONGO_DATABASE}?replicaSet=rs01&authSource=${MONGO_DATABASE}&tls=true"

echo "MONGO URI: ${SPRING_DATA_MONGODB_URI}"
docker run -d --name sausage-backend \
  -p 8080:8080 \
  --network sausage_network \
  -e SPRING_CLOUD_VAULT_ENABLED=false \
  -e SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
  -e SPRING_DATASOURCE_URL="jdbc:postgresql://${PSQL_HOST}:${PSQL_PORT}/${PSQL_DBNAME}" \
  -e SPRING_DATASOURCE_USERNAME="${PSQL_USER}" \
  -e SPRING_DATASOURCE_PASSWORD="${PSQL_PASSWORD}" \
  -e REPORT_PATH="/tmp/reports" \
  -e LOG_PATH="/tmp/logs" \
  "${CI_REGISTRY_IMAGE}"/sausage-backend:${VERSION}
