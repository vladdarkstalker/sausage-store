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
  --network sausage_network \
  -p 8080:8080 \
  -e SPRING_CLOUD_VAULT_HOST=vault \
  -e SPRING_CLOUD_VAULT_PORT=8200 \
  -e VAULT_TOKEN="${VAULT_TOKEN}" \
  -e SPRING_DATASOURCE_URL="jdbc:postgresql://${PSQL_HOST}:${PSQL_PORT}/${PSQL_DBNAME}?sslmode=require" \
  ${CI_REGISTRY_IMAGE}/sausage-backend:${VERSION}
  