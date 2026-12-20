#!/usr/bin/env bash
set -euo pipefail

IMAGE="docker-alpine-s6-pkg-list"
OUTPUT_FILE="packages.txt"

# Build the image so the list reflects the final layers
# (base alpine + apk upgrade + s6 overlay + build deps)
docker build -t "${IMAGE}" -f Dockerfile_alpine .

mkdir mydata

docker run --rm -v mydata:/mydata "${IMAGE}" sh -c 'apk info --installed > /mydata/packages.txt'

mv mydata/"${OUTPUT_FILE}" .
rm -rf mydata

if [ -z "$(git status --porcelain)" ]; then
  # Working directory clean
  echo "No changes to the package list!"
else
  # Uncommitted changes
  git add "${OUTPUT_FILE}"
  git commit -m "update package list"
  git push
fi
