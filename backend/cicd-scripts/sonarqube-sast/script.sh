#!/bin/bash

set -euo pipefail
cd backend
mvn -B verify
mvn -B sonar:sonar \
      -Dsonar.qualitygate.wait=true \
      -Dsonar.projectKey="${SONAR_PROJECT_KEY_BACK}" \
      -Dsonar.host.url="${SONARQUBE_URL}" \
      -Dsonar.login="${SONAR_LOGIN_BACK}" \
      -Dsonar.projectName="SausageStore" 