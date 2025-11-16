#!/bin/bash

tar -czf "frontend-${VERSION}.tar.gz" -C frontend dist
echo "Uploading to ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/frontend-${VERSION}.tar.gz"
curl -v --fail -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" \
        --upload-file "frontend-${VERSION}.tar.gz" \
        "${NEXUS_REPO_URL}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/frontend-${VERSION}.tar.gz"
        