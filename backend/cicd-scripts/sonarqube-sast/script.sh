#!/bin/bash

set -euo pipefail
cd backend
mvn -B verify
mvn -B org.sonarsource.scanner.maven:sonar-maven-plugin:3.10.0.2594:sonar \
      -Dsonar.qualitygate.wait=true \
      -Dsonar.projectKey="${SONAR_PROJECT_KEY_BACK}" \
      -Dsonar.host.url="${SONARQUBE_URL}" \
      -Dsonar.login="${SONAR_LOGIN_BACK}" \
      -Dsonar.projectName="SausageStore" 
      