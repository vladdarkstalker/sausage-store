#!/bin/bash

sonar-scanner \
      -Dsonar.projectKey=${SONAR_PROJECT_KEY_FRONT} \
      -Dsonar.host.url=${SONARQUBE_URL} \
      -Dsonar.login=${SONAR_LOGIN_FRONT} \
      -Dsonar.projectBaseDir=frontend \
      -Dsonar.sources=src \
      -Dsonar.exclusions=**/node_modules/**,**/dist/**,**/e2e/** \
      -Dsonar.tests=e2e \
      -Dsonar.test.exclusions=**/node_modules/**,**/dist/**
      