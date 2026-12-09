#!/usr/bin/env bash
# Builds and pushes a multi-arch image with buildx, retrying with backoff on
# transient failures (retries hit the build cache, so only the push repeats).
# Usage: build/push-with-retry.sh <image> <platforms>
set -euo pipefail

image="$1"
platforms="$2"
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

max_attempts=4
attempt=1
while true; do
  echo "Push attempt ${attempt}/${max_attempts} ($image, $platforms)..."
  if docker buildx build --platform "$platforms" -f Dockerfile.debian -t "$image" --push .; then
    echo "Push succeeded."
    break
  fi
  if [ "$attempt" -ge "$max_attempts" ]; then
    echo "Push failed after ${max_attempts} attempts."
    exit 1
  fi
  sleep_seconds=$((attempt * 10))
  echo "Push failed; retrying in ${sleep_seconds}s..."
  sleep "$sleep_seconds"
  attempt=$((attempt + 1))
done
