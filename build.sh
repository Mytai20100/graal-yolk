#!/usr/bin/env bash
set -euo pipefail

IMAGE="ghcr.io/mytai20100/graal-yolk"
VERSIONS=("17" "21" "25")

for v in "${VERSIONS[@]}"; do
  echo "==> Building JAVA_VERSION=${v}"
  docker build --build-arg JAVA_VERSION="${v}" -t "${IMAGE}:${v}" .
  echo "==> Pushing ${IMAGE}:${v}"
  docker push "${IMAGE}:${v}"
done

echo "==> Done. Pushed: ${VERSIONS[*]}"