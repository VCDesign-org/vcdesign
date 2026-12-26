# vcdesign.org の反映手順

vcdesign.org は、Lightsail インスタンスの nginx で、`site/` をそのまま静的に配信している。
ビルドはない。main の `site/` が変わると、GitHub Actions（`.github/workflows/deploy.yml`）が検査してから `scripts/deploy.sh` で反映する。

```text
main への push（site/ の変更） ─▶ GitHub Actions
                                   1. 検査（yamllint、validate_docs.sh）
                                   2. rsync → /home/vcdesign/www/vcdesign.org/releases/<日時>/
                                   3. current のシンボリックリンクを切り替え
```

- リリースごとにフォルダを分け、最後にリンクを切り替えるので、転送中に中途半端なページが見えることはない
- 静的ファイルの入れ替えだけなので nginx の reload は不要（Actions に sudo 権限を持たせずに済む）
- `--link-dest` で前回分をハードリンクするため、送るのは変更分だけ
- 直近 5 世代を残す。切り戻しは `ln -sfn releases/<前の日時> current` だけ
- `site/` の隠しファイル（`.gitignore`、`.DS_Store`）は送らない。nginx も隠しファイルは配信しない
- 反映は sudo 権限のない専用ユーザー `vcdesign` で行う。反映用の鍵が漏れても、書き換えられるのは vcdesign.org のファイルだけで、同じサーバーのほかのサイトやサーバーの設定には届かない

以前はお名前.com のレンタルサーバーに手作業の rsync で上げていた（2026-12 に移行）。

---

## 1. サーバー側（初回のみ）

前提：`vcdesign.org` と `www.vcdesign.org` の DNS（A レコード）が <SERVER_IP> を向いていること。向いていないと certbot が失敗する。
nginx の設定と公開フォルダは、DNS が届く前に用意しておく。設定がないと、vcdesign.org へのアクセスに nginx の既定のサイトが応答する。

```bash
# 反映専用のユーザー（sudo 権限なし）と公開フォルダ
sudo useradd -m -s /bin/bash vcdesign
sudo chmod 711 /home/vcdesign            # nginx がフォルダをたどれるように（中身の一覧は見せない）
sudo -u vcdesign mkdir -p /home/vcdesign/www/vcdesign.org/releases

# nginx（このリポジトリの deploy/nginx/vcdesign.conf）
sudo cp vcdesign.conf /etc/nginx/conf.d/vcdesign.conf
sudo nginx -t && sudo systemctl reload nginx
```

nginx の root は `/home/vcdesign/www/vcdesign.org/current`。初回の反映までは current が無いので 404 になる。

certbot（下）は `/etc/nginx/conf.d/vcdesign.conf` に HTTPS の設定を書き足す。**証明書を取ったあとは、リポジトリの vcdesign.conf で上書きしない**（HTTPS の設定が消える）。変えるときは、サーバー上のファイルを直接直してから `sudo nginx -t` で確かめる。
反映（3 か 5）のあと、DNS が届く前でも次で表示を確かめられる。

```bash
curl -sI --resolve vcdesign.org:80:<SERVER_IP> http://vcdesign.org/
curl -sI --resolve vcdesign.org:80:<SERVER_IP> http://vcdesign.org/en/
```

DNS が届いたら HTTPS にする。

```bash
sudo certbot --nginx -d vcdesign.org -d www.vcdesign.org --non-interactive --agree-tos --redirect
```

`deploy/nginx/vcdesign.conf` は IP ごとに速度（10 件/秒、瞬間 40 件まで）と同時接続（20）を制限している。
同じインスタンスのほかのサイトを、vcdesign.org への大量のアクセスで巻き込まないためである。
超えたアクセスには 429 を返す。

## 2. 反映用の SSH 鍵（vcdesign ユーザー専用）

GitHub に登録する鍵は、**ec2-user ではなく vcdesign ユーザーに登録する**。
authorized_keys のオプション（`restrict` や `no-pty` など）が止めるのは転送や端末の割り当てで、コマンドの実行は止めない。
`scripts/deploy.sh` も、この鍵でサーバー上のコマンドを実行する。ec2-user に登録すると、鍵が漏れたときに sudo を含めてサーバー全体を操作される。
vcdesign ユーザーなら、書き換えられるのは `/home/vcdesign` の中だけになる（誰でも読めるファイルの閲覧などは残る）。

```bash
# 手元（Mac）で作成。Actions と手元からの反映の両方で使う
ssh-keygen -t ed25519 -C "deploy@vcdesign" -f ~/.ssh/vcdesign-deploy -N ''
cat ~/.ssh/vcdesign-deploy.pub        # 次でサーバーに登録する公開鍵

# サーバーで、vcdesign ユーザーの authorized_keys に登録（restrict で転送などを禁止）
sudo -u vcdesign bash -c 'umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys' <<'EOF'
restrict ssh-ed25519 AAAA... deploy@vcdesign
EOF

# 手元で、つながることを確かめる（ホスト鍵も known_hosts 用に控える）
ssh -i ~/.ssh/vcdesign-deploy vcdesign@<SERVER_IP> 'id; ls ~/www/vcdesign.org'
ssh-keyscan -t ed25519 <SERVER_IP>
```

不要になったら、vcdesign ユーザーの authorized_keys の該当行を消すだけで無効化できる。

## 3. GitHub の設定（vcdesign リポジトリ）

Settings → Secrets and variables → Actions に登録する。

| 種類 | 名前 | 値 |
| --- | --- | --- |
| Secret | `DEPLOY_HOST` | `<SERVER_IP>` |
| Secret | `DEPLOY_USER` | `vcdesign` |
| Secret | `DEPLOY_SSH_KEY` | `vcdesign-deploy`（専用の秘密鍵）の中身 |
| Secret | `DEPLOY_KNOWN_HOSTS` | `ssh-keyscan` の出力（未登録なら毎回 keyscan するが、なりすましに弱い） |
| Variable | `DEPLOY_PATH` | 省略時 `/home/vcdesign/www/vcdesign.org` |

`DEPLOY_HOST` と `DEPLOY_SSH_KEY` が未登録の間は、Actions は検査だけ行い反映を飛ばす。
登録後の初回は、Actions の deploy-site を手動実行（Run workflow）すれば、site/ を変えなくても反映できる。

## 4. マージ前（PR の段階）

1. CI が通っていることを確認する。手元でも同じ検査を実行できる。

   ```bash
   yamllint -c .yamllint archive/v2/specs
   python3 archive/v2/specs/schemas/tenure_check.py --self-test
   python3 archive/v2/specs/schemas/tenure_check.py archive/v2/specs/examples
   bash .github/scripts/validate_docs.sh     # サイトのリンク・日英の対応・v1 語彙の検査を含む
   ```

2. ブラウザで確認する。

   ```bash
   python3 -m http.server -d site 8000
   # http://localhost:8000/     日本語トップ
   # http://localhost:8000/en/  英語トップ
   # http://localhost:8000/v2/  仕様 v2（参考）
   # http://localhost:8000/v1/  過去の資料（v1 以前）
   ```

## 5. 手元から反映する場合

```bash
DEPLOY_HOST=<SERVER_IP> DEPLOY_USER=vcdesign DEPLOY_PATH=/home/vcdesign/www/vcdesign.org \
  DEPLOY_SSH_KEY=~/.ssh/vcdesign-deploy bash scripts/deploy.sh
```

リポジトリのルートで、main を最新にしてから実行する。

## 6. 反映後の確認

```bash
for u in / /en/ /value-continuity/ /tddd/ /projects/ /value-review/ /vms/ /vms/marketing/ /re-derivation-layer/ \
         /v2/ /v2/core/ /v2/decision/ /v2/examples/ /v2/ai/ /v2/migration/ /en/v2/ /en/v2/core/ \
         /use/ /en/use/ /ai-agents/ /en/ai-agents/ /examples/ /examples/ec-site/ /en/examples/ /lineage/ \
         /v1/ /v1/v1/ /v1/boa/ /en/v1/ /v1/research/deepresearch-2026-01.pdf /assets/og-ja.png /assets/favicon.svg \
         /sitemap.xml /robots.txt; do
  printf '%s %s\n' "$(curl -s -o /dev/null -w '%{http_code}' "https://vcdesign.org$u")" "$u"
done
# すべて 200 であること。

curl -s -o /dev/null -w '%{http_code}\n' https://vcdesign.org/no-such-page/   # 404（日本語の 404 ページ）
curl -s -o /dev/null -w '%{http_code}\n' https://vcdesign.org/.gitignore      # 403 または 404
```

ブラウザでも、日本語トップ、英語トップ、スマートフォン表示を一度ずつ確かめる。

## 切り戻し

```bash
ssh -i ~/.ssh/vcdesign-deploy vcdesign@<SERVER_IP>
cd ~/www/vcdesign.org && ls releases/   # 世代を確認
ln -sfn releases/<戻したい日時> current
```

## 移行メモ：ec2-user から vcdesign ユーザーへ（2026-12、一度だけ）

最初の公開は ec2-user の `/home/ec2-user/www/vcdesign.org` で行った。公開を止めずに vcdesign ユーザーへ移す手順。

1. §1 のうち、vcdesign ユーザーと公開フォルダを作る（nginx の設定はまだ変えない）
2. §2 で鍵を作って登録し、§5 で新しい場所へ反映する
3. nginx が新しい場所を読めることを確かめる

   ```bash
   sudo -u nginx test -r /home/vcdesign/www/vcdesign.org/current/index.html && echo OK
   ```

4. nginx の root を切り替える。certbot の書き足した HTTPS の設定を残すため、ファイルを差し替えずに置き換える

   ```bash
   sudo sed -i 's#/home/ec2-user/www/vcdesign.org/current#/home/vcdesign/www/vcdesign.org/current#' /etc/nginx/conf.d/vcdesign.conf
   grep -n 'root' /etc/nginx/conf.d/vcdesign.conf
   sudo nginx -t && sudo systemctl reload nginx
   ```

5. §6 で確かめてから、古い場所を消す：`rm -rf /home/ec2-user/www/vcdesign.org`
6. §3 で GitHub に登録し、Actions の deploy-site を手動実行して自動反映を確かめる

## 構成

転送ページは置かない。すべてのページは、トップ（日英）からリンクをたどって行けるようにする（CI が検査する）。
404 ページ（`site/404.html`、`site/en/404.html`）は nginx が表示するので、検査では起点として扱う。

| 場所 | 内容 |
| --- | --- |
| `site/` | 日本語（ルート）。今の版のページ |
| `site/en/` | 英語。日本語と同じ構成 |
| `site/v2/`、`site/en/v2/` | 仕様 v2 の解説（参考資料） |
| `site/v1/`、`site/en/v1/` | 過去の資料（v1 以前。歴史的ドキュメントの注意書きが必須。CI で検査） |
| `site/assets/site.css` | 共通スタイル |
| `site/css/`、`site/en/css/` | 過去の資料（v1）のページが使う、以前からのスタイル |
| `deploy/nginx/vcdesign.conf` | サーバーの nginx 設定（`/etc/nginx/conf.d/` に置く） |
| `scripts/deploy.sh` | 反映スクリプト |

新しいページを足すときは、日本語と英語の両方に同じパスで置く（CI が対応を検査する）。
v1 の語彙は、`v1/`、`v2/migration/`、`value-review/`、`vms/` の外では使わない（CI が検査する）。
