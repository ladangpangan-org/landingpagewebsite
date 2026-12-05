#!/bin/bash
# Forced command of the website's GitHub Actions key. Install on the VPS as /root/gh-deploy-landingpage-web.sh (a COPY of this file;
# it does not self-update: scp it after changing it here). Deploys origin/main of ladangpangan-org/landingpagewebsite into
# /docker/ladang-landingpage-web (a git checkout; compose project ladang-landingpage-web). Touches nothing else on the VPS.
# Order: lock -> fetch -> dirty check -> keep rollback image -> build -> up -> check https://ladangpangan.id -> roll back on failure.
# Pushes that only touch docs, CI files or deploy/ rebuild nothing. The site has no data, so there is nothing to back up.
LOG=/root/gh-landingpage-web-deploy.log
exec > >(tee -a "$LOG") 2>&1
DIR=/docker/ladang-landingpage-web
PROJECT=ladang-landingpage-web
IMG=ladang-landingpage-web-web
echo "=== $(date -u '+%F %T') UTC  gh-deploy-landingpage-web start ==="
exec 9>/root/.deploy.lock
flock -w 1200 9 || { echo "another deploy holds the lock (waited 20 min)"; exit 1; }   # shared with the ERP/marketplace/productivity deploys
cd "$DIR" || exit 1
set -u

git fetch --quiet origin main || { echo "git fetch failed"; exit 1; }
OLD=$(git rev-parse HEAD); NEW=$(git rev-parse origin/main)
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then echo "refusing: tracked files were edited on the VPS"; git status --short; exit 1; fi
echo "current $OLD  ->  target $NEW"
[ "$OLD" = "$NEW" ] && echo "already up to date; re-checking the site only"

# the site answers through Traefik on this host; every page must be 200 and the home page must be the real one
check() {
  for i in $(seq 1 20); do
    ok=1
    for p in / /kontak /bisnis; do
      [ "$(curl -s -o /dev/null -m 10 -w '%{http_code}' --resolve ladangpangan.id:443:127.0.0.1 "https://ladangpangan.id$p")" = 200 ] || ok=0
    done
    [ $ok = 1 ] && curl -s -m 10 --resolve ladangpangan.id:443:127.0.0.1 https://ladangpangan.id/ | grep -q 'Ladang Pangan' && return 0
    sleep 3
  done
  return 1
}

if [ "$OLD" != "$NEW" ]; then
  docker tag "$IMG:latest" "$IMG:rollback" 2>/dev/null || echo "no previous image to keep"
  CHANGED=$(git diff --name-only "$OLD" "$NEW")
  git reset -q --hard "$NEW"
  if ! echo "$CHANGED" | grep -qvE '^([.]github/|deploy/|.*[.]md$)'; then
    echo "only .github/deploy/docs changed: no rebuild"
  else
    echo "changed files: $(echo "$CHANGED" | wc -l)"
    if ! docker compose -p "$PROJECT" build web; then echo "BUILD FAILED, nothing was restarted"; git reset -q --hard "$OLD"; exit 1; fi
    docker compose -p "$PROJECT" up -d web
  fi
fi

if check; then
  echo "[$(date -u +%T)] DEPLOY OK  now running $(git rev-parse --short HEAD)"
  exit 0
fi
echo "SITE CHECK FAILED -> rolling back to $OLD"
git reset -q --hard "$OLD"
docker tag "$IMG:rollback" "$IMG:latest" 2>/dev/null
docker compose -p "$PROJECT" up -d --no-build web
check && echo "ROLLED BACK, site healthy on $(git rev-parse --short HEAD)" || echo "ROLLBACK ALSO FAILED: look at: docker logs ${PROJECT}-web-1 and docker logs traefik"
exit 1
