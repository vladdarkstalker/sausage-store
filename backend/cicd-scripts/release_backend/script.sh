#!/bin/bash

set -euo pipefail
cd backend
echo "Release version: ${VERSION}"
NEXUS_BASE="${NEXUS_REPO_URL%/}"
REPO_URL="${NEXUS_BASE}/repository/${NEXUS_REPO_BACKEND_NAME}"
echo "Deploying to: ${REPO_URL}"
mvn -B versions:set -DnewVersion="${VERSION}" -DgenerateBackupPoms=false
mvn -B deploy -DskipTests \
    -Dmaven.repo.local="${MAVEN_REPO_PATH}" \
    -s ../.ci/settings.xml \
    -DaltDeploymentRepository=sausage-store::default::"${REPO_URL}" \
    -Dproject.scm.disabled=true