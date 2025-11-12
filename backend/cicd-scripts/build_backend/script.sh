#!/bin/bash

set -euo pipefail
cd backend
mvn -B -Dmaven.repo.local="${MAVEN_REPO_PATH}" -DskipTests clean package
JAR_PATH="$(ls -1 target/*.jar | head -n1)"
'echo "Jar: ${JAR_PATH}"'
test -f "${JAR_PATH}"
