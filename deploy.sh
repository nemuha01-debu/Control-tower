#!/usr/bin/env bash
# 저장소(nemuha01-debu/Control-tower)에 index.html을 올리고 배포 URL을 확인합니다.
# GitHub Pages '켜기'는 이 앱 토큰에 Pages 권한이 없어 API로 안 됩니다(403).
# 아직 꺼져 있으면 저장소 Settings → Pages 에서 main / (root) 로 한 번만 켜면 됩니다.
set -u
OWNER=nemuha01-debu
REPO=Control-tower
DIR="$(cd "$(dirname "$0")" && pwd)"

echo "== 1) 저장소 확인"
if ! gh api "repos/$OWNER/$REPO" --jq '.full_name' >/dev/null 2>&1; then
  echo "저장소 $OWNER/$REPO 가 아직 없습니다(또는 앱 권한에 포함되지 않았습니다)."
  exit 10
fi

echo "== 2) 푸시"
cd "$DIR" || exit 1
git push -u origin main || { echo "푸시 실패"; exit 20; }

echo "== 3) Pages 상태"
if gh api "repos/$OWNER/$REPO/pages" --jq '"Pages 켜짐: \(.html_url) (\(.status // "building"))"' 2>/dev/null; then
  :
else
  echo "Pages 가 아직 꺼져 있습니다. 브라우저에서 한 번만 켜 주세요:"
  echo "  https://github.com/$OWNER/$REPO/settings/pages  →  Source: Deploy from a branch → main / (root) → Save"
fi

echo "== 4) 배포 URL 확인 (최대 3분)"
URL="https://$(echo "$OWNER" | tr '[:upper:]' '[:lower:]').github.io/$REPO/"
for i in $(seq 1 18); do
  CODE="$(curl -s -o /dev/null -w '%{http_code}' "$URL")"
  echo "  [$i] $URL -> $CODE"
  [ "$CODE" = "200" ] && break
  sleep 10
done
echo "최종: $URL ($CODE)"
