#!/usr/bin/env bash
# site/ を Lightsail に rsync で転送し、シンボリックリンクの切り替えで公開する（hiro-base と同じ方式）。
#
#   <DEPLOY_PATH>/releases/<日時>/   … 転送先（前回分を --link-dest にして差分だけ送る）
#   <DEPLOY_PATH>/current -> releases/<日時>   … nginx の root はここを向ける
#
# 必要な環境変数:
#   DEPLOY_HOST  例: 52.192.183.176
#   DEPLOY_USER  例: vcdesign（sudo 権限のない反映専用ユーザー。ec2-user は使わない）
#   DEPLOY_PATH  例: /home/vcdesign/www/vcdesign.org
# 任意:
#   DEPLOY_PORT (既定 22) / DEPLOY_SSH_KEY（秘密鍵のパス）/ KEEP_RELEASES (既定 5) / SITE_DIR (既定 site)
set -euo pipefail

: "${DEPLOY_HOST:?DEPLOY_HOST を設定してください}"
: "${DEPLOY_USER:?DEPLOY_USER を設定してください}"
: "${DEPLOY_PATH:?DEPLOY_PATH を設定してください}"
PORT="${DEPLOY_PORT:-22}"
KEEP="${KEEP_RELEASES:-5}"
SRC="${SITE_DIR:-site}"

[ -f "$SRC/index.html" ] || { echo "$SRC/index.html がありません。リポジトリのルートで実行してください" >&2; exit 1; }

SSH_OPTS=(-p "$PORT" -o BatchMode=yes)
[ -n "${DEPLOY_SSH_KEY:-}" ] && SSH_OPTS+=(-i "$DEPLOY_SSH_KEY")
REMOTE="$DEPLOY_USER@$DEPLOY_HOST"
RELEASE="$(date -u +%Y%m%d%H%M%S)"
RELEASES="$DEPLOY_PATH/releases"

echo "==> $REMOTE:$RELEASES/$RELEASE へ転送"
ssh "${SSH_OPTS[@]}" "$REMOTE" "mkdir -p '$RELEASES'"
PREV="$(ssh "${SSH_OPTS[@]}" "$REMOTE" "readlink '$DEPLOY_PATH/current' || true")"

# 隠しファイル（site/.gitignore、.DS_Store）は送らない。
# macOS 標準の rsync（openrsync、2.6.9）は --chmod に対応しないので、権限は転送後にサーバー側で揃える
RSYNC_OPTS=(-az --delete --exclude '.*')
# readlink は相対パス（releases/<日時>）を返すが、--link-dest は転送先からの相対になるので絶対パスにする
case "$PREV" in
  "") ;;
  /*) RSYNC_OPTS+=(--link-dest="$PREV") ;;
  *) RSYNC_OPTS+=(--link-dest="$DEPLOY_PATH/$PREV") ;;
esac
rsync "${RSYNC_OPTS[@]}" -e "ssh ${SSH_OPTS[*]}" "$SRC/" "$REMOTE:$RELEASES/$RELEASE/"

echo "==> 権限を揃え、current を切り替え、古いリリースを削除（$KEEP 世代を保持）"
ssh "${SSH_OPTS[@]}" "$REMOTE" bash -s -- "$DEPLOY_PATH" "$RELEASE" "$KEEP" <<'EOS'
set -euo pipefail
cd "$1"
# nginx が読めるように、ディレクトリは 755、ファイルは 644 にする
find "releases/$2" -type d -exec chmod 755 {} +
find "releases/$2" -type f -exec chmod 644 {} +
ln -sfn "releases/$2" current.tmp && mv -Tf current.tmp current
ls -1d releases/*/ | sort -r | tail -n +"$(( $3 + 1 ))" | xargs -r rm -rf
EOS

echo "==> 完了: $RELEASE"
