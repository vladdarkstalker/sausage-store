#! /bin/bash
set -xe
docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
docker network create -d bridge sausage_network || true
docker rm -f sausage-backend || true
docker run --rm -d --name sausage-backend \
     -p 8080:8080 \
     --network sausage_network \
     -e SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
     -e SPRING_DATASOURCE_URL="jdbc:postgresql://${PSQL_HOST}:${PSQL_PORT}/${PSQL_DBNAME}" \
     -e SPRING_DATASOURCE_USERNAME="${PSQL_USER}" \
     -e SPRING_DATASOURCE_PASSWORD="${PSQL_PASSWORD}" \
     "${CI_REGISTRY_IMAGE}"/sausage-backend:${VERSION}
