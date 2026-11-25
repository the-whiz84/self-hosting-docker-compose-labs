#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:?Usage: $0 <image:tag>}"

docker pull "$IMAGE" >/dev/null
docker image inspect "$IMAGE" \
  --format '{{index .RepoDigests 0}}'
