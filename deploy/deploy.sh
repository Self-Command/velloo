#!/usr/bin/env bash
set -euo pipefail

cd /opt/velloo-deploy

repo="${VELLOO_REPO:-Self-Command/velloo}"
archive="$(mktemp /tmp/velloo-image-linux-amd64.XXXXXX.tar.gz)"
sumfile="${archive}.sha256"
trap 'rm -f "$archive" "$sumfile"' EXIT

base="https://github.com/${repo}/releases/latest/download"
stamp="$(date +%s)"

curl -fL --retry 5 --retry-all-errors --connect-timeout 20 --max-time 900 \
  "$base/velloo-image-linux-amd64.tar.gz?download=$stamp" \
  -o "$archive"
curl -fL --retry 5 --retry-all-errors --connect-timeout 20 --max-time 60 \
  "$base/velloo-image-linux-amd64.tar.gz.sha256?download=$stamp" \
  -o "$sumfile"

expected="$(awk 'NR == 1 { print $1 }' "$sumfile")"
actual="$(sha256sum "$archive" | awk '{ print $1 }')"
if [[ ! "$expected" =~ ^[0-9a-f]{64}$ || "$actual" != "$expected" ]]; then
  echo "SHA256 verification failed for the Velloo release image" >&2
  exit 1
fi
echo "Verified Velloo release image: $actual"

old_image="$(docker image inspect --format '{{.Id}}' velloo:latest 2>/dev/null || true)"
docker load --input "$archive"
docker compose -f compose.yml up -d --force-recreate --wait

for attempt in $(seq 1 120); do
  if curl -fsS http://127.0.0.1:4400/api/health >/dev/null 2>&1; then
    new_image="$(docker image inspect --format '{{.Id}}' velloo:latest)"
    if [[ -n "$old_image" && "$old_image" != "$new_image" ]]; then
      docker image rm "$old_image" >/dev/null 2>&1 || true
    fi
    docker compose -f compose.yml ps
    exit 0
  fi
  sleep 2
done

echo "Velloo did not become healthy in time" >&2
docker compose -f compose.yml ps >&2
docker compose -f compose.yml logs --tail=160 velloo >&2
exit 1

