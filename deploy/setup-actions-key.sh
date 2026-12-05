#!/bin/bash
# ONE-TIME setup of the GitHub Actions deploy key for this site. Run by the OWNER from Git Bash on the owner's PC (needs `ssh` to the VPS
# and `gh` logged in as an org owner):   bash deploy/setup-actions-key.sh root@<vps-ip>
# What it does: makes a new ssh key on the VPS that can ONLY run /root/gh-deploy-landingpage-web.sh (forced command, no shell, no
# forwarding), stores its private half as the repo secret VPS_SSH_KEY_LANDINGPAGE_WEB (plus VPS_HOST / VPS_USER), then deletes the
# private key file from the VPS. Nothing is printed. Undo: delete the line ending in "github-actions-landingpage-web" from
# /root/.ssh/authorized_keys (a backup authorized_keys.bak-<date> is made first) and the three secrets in the repo settings.
set -euo pipefail
TARGET=${1:?usage: bash deploy/setup-actions-key.sh root@<vps-ip>}
REPO=ladangpangan-org/landingpagewebsite
K=/root/.ssh/gh-actions-landingpage-web
ssh -4 -o BatchMode=yes "$TARGET" "set -e
  test -x /root/gh-deploy-landingpage-web.sh
  grep -q github-actions-landingpage-web /root/.ssh/authorized_keys && { echo 'key already installed'; exit 1; }
  cp -p /root/.ssh/authorized_keys /root/.ssh/authorized_keys.bak-\$(date +%Y%m%d)
  ssh-keygen -q -t ed25519 -N '' -C github-actions-landingpage-web -f $K
  echo \"command=\\\"/root/gh-deploy-landingpage-web.sh\\\",no-port-forwarding,no-agent-forwarding,no-X11-forwarding,no-pty \$(cat $K.pub)\" >> /root/.ssh/authorized_keys"
ssh -4 -o BatchMode=yes "$TARGET" "cat $K" | gh secret set VPS_SSH_KEY_LANDINGPAGE_WEB -R "$REPO"
printf '%s' "${TARGET#*@}" | gh secret set VPS_HOST -R "$REPO"
printf '%s' "${TARGET%@*}" | gh secret set VPS_USER -R "$REPO"
ssh -4 -o BatchMode=yes "$TARGET" "shred -u $K; rm -f $K.pub"
gh secret list -R "$REPO"
echo "Done. Test: GitHub > Actions > Deploy website > Run workflow."
