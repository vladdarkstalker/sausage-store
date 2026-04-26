#!/bin/sh
set -eu

PROJECT_NAME="${CI_PROJECT_NAME:-sausage-store}"
NEW_VERSION="${BACKEND_VERSION:-$VERSION}"

echo "Using backend image tag: ${NEW_VERSION}"

docker login -u "${CI_REGISTRY_USER}" -p "${CI_REGISTRY_PASSWORD}" "${CI_REGISTRY}"

export BACKEND_VERSION="${NEW_VERSION}"

blue_running="false"
green_running="false"

if docker ps --format '{{.Names}}' | grep -q 'backend-blue'; then
  blue_running="true"
fi

if docker ps --format '{{.Names}}' | grep -q 'backend-green'; then
  green_running="true"
fi

if [ "${blue_running}" = "true" ]; then
  ACTIVE_COLOR="blue"
  NEW_COLOR="green"
else
  ACTIVE_COLOR="green"
  NEW_COLOR="blue"
fi

echo "Active color: ${ACTIVE_COLOR}"
echo "Deploying new color: ${NEW_COLOR}"

docker compose pull "backend-${NEW_COLOR}" || true

docker compose up -d --no-deps "backend-${NEW_COLOR}"

echo "Waiting for backend-${NEW_COLOR} to become healthy..."

CONTAINER_ID="$(docker compose ps -q "backend-${NEW_COLOR}")"

if [ -z "${CONTAINER_ID}" ]; then
  echo "Failed to get container id for backend-${NEW_COLOR}"
  exit 1
fi

ATTEMPTS=30
SLEEP_SECONDS=5
i=1

while [ "$i" -le "$ATTEMPTS" ]; do
  STATUS="$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}no-healthcheck{{end}}' "${CONTAINER_ID}")"
  echo "Attempt ${i}/${ATTEMPTS}: health status = ${STATUS}"

  if [ "${STATUS}" = "healthy" ]; then
    echo "backend-${NEW_COLOR} is healthy"
    break
  fi

  if [ "${STATUS}" = "unhealthy" ]; then
    echo "backend-${NEW_COLOR} became unhealthy"
    docker logs "${CONTAINER_ID}" || true
    exit 1
  fi

  sleep "${SLEEP_SECONDS}"
  i=$((i + 1))
done

FINAL_STATUS="$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}no-healthcheck{{end}}' "${CONTAINER_ID}")"

if [ "${FINAL_STATUS}" != "healthy" ]; then
  echo "backend-${NEW_COLOR} did not become healthy in time"
  docker logs "${CONTAINER_ID}" || true
  exit 1
fi

echo "Stopping old color backend-${ACTIVE_COLOR} if it exists..."
docker compose stop "backend-${ACTIVE_COLOR}" || true
docker compose rm -f "backend-${ACTIVE_COLOR}" || true

echo "Blue-green deploy finished successfully"
