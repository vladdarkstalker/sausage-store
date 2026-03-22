#!/bin/bash
set -xe
docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
docker network create sausage_network || true
docker rm -f sausage-frontend || true
docker run -d \
  --name sausage-frontend \
  -p 80:80 \
  --restart=always \
  --network=sausage_network \
  -v /tmp/frontend/default.conf:/etc/nginx/conf.d/default.conf \
  ${CI_REGISTRY_IMAGE}/sausage-frontend:${VERSION}
