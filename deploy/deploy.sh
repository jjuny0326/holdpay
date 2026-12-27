#!/usr/bin/env bash
# 사용법: deploy.sh <이미지 태그>
set -euo pipefail

NEW_TAG="${1:?사용법: deploy.sh <이미지 태그>}"
cd "$HOME/holdpay"

PREV_TAG=$(grep '^IMAGE_TAG=' .env | cut -d= -f2)
echo "[deploy] ${PREV_TAG} -> ${NEW_TAG}"

set_tag() {
  sed -i "s/^IMAGE_TAG=.*/IMAGE_TAG=$1/" .env
}

wait_healthy() {
  for _ in $(seq 1 30); do
    if curl -fsS http://localhost/actuator/health 2>/dev/null | grep -q '"status":"UP"'; then
      return 0
    fi
    sleep 5
  done
  return 1
}

set_tag "$NEW_TAG"
docker compose pull app
docker compose up -d app

if wait_healthy; then
  echo "[deploy] 성공: ${NEW_TAG}"
  docker image prune -f > /dev/null
  exit 0
fi

echo "[deploy] health 확인 실패. 최근 로그:"
docker compose logs --tail 80 app || true

echo "[deploy] ${PREV_TAG}(으)로 되돌립니다"
set_tag "$PREV_TAG"
docker compose up -d app
if wait_healthy; then
  echo "[deploy] 되돌리기 완료"
else
  echo "[deploy] 되돌리기도 실패. 직접 확인이 필요합니다"
fi
exit 1