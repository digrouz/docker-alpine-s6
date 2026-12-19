#!/usr/bin/env bash
set -euo pipefail

IMAGE="docker-alpine-s6-pkg-list"
OUTPUT_FILE="packages.txt"

# Build the image so the list reflects the final layers
# (base alpine + apk upgrade + s6 overlay + build deps)
docker build -t "${IMAGE}" -f Dockerfile_alpine .

touch "${OUTPUT_FILE}"
docker run --rm -v "${OUTPUT_FILE}":"/${OUTPUT_FILE}" "${IMAGE}" sh -c 'apk info --installed > /packages.txt'

if [ -z "$(git status --porcelain)" ]; then
  # Working directory clean
  echo "No changes to the package list!"
else
  # Uncommitted changes
  git add "${OUTPUT_FILE}"
  git commit -m "update package list"
  git push
fi
