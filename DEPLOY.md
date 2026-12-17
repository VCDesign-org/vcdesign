# vcdesign.org の反映手順

vcdesign.org は、手元の `site/` を rsync でレンタルサーバーへ同期して公開している。
GitHub の main へのマージだけではサイトは切り替わらない。**マージのあと、この手順でアップロードしたときに切り替わる。**

```bash
rsync -avz --delete \
  -e "ssh -i ~/.ssh/mykey2.pem -p 8022 -o IdentitiesOnly=yes" \
  --exclude ".git" \
  --exclude "node_modules" \
  --exclude "_tools" \
  --exclude ".DS_Store" \
  --exclude "README.md" \
  ./site/ r3762884@www336.onamae.ne.jp:~/public_html/vcdesign.org/
```

`--delete` があるため、**`site/` にないファイルはサーバーから消える**。
サーバーにだけ置いたファイル（検索エンジンの所有権確認ファイル、`.htaccess` など）があれば、先に `site/` に入れるか `--exclude` に足す。

---

## 1. マージ前（PR の段階）

1. CI が通っていることを確認する。手元でも同じ検査を実行できる。

   ```bash
   yamllint -c .yamllint specs/**/*.yaml
   python3 specs/schemas/tenure_check.py --self-test
   python3 specs/schemas/tenure_check.py specs/examples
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

## 2. マージ後のアップロード

1. main を最新にする。

   ```bash
   git switch main
   git pull origin main
   ```

2. `site/` に余計なファイルがないことを確かめる。`site/.gitignore` で無視しているファイル（`repo/` など）も rsync ではアップロードされる。

   ```bash
   git status --short --ignored site/
   # 何も表示されなければよい（.DS_Store は rsync で除外される）
   ```

3. サーバー上の現行サイトを控えておく（戻すため）。

   ```bash
   ssh -i ~/.ssh/mykey2.pem -p 8022 -o IdentitiesOnly=yes r3762884@www336.onamae.ne.jp \
     'tar czf ~/vcdesign-backup-$(date +%Y%m%d%H%M).tgz -C ~/public_html vcdesign.org'
   ```

4. **ドライラン**で、消えるファイルを確認する（`-n` を付けると何も変更しない）。

   ```bash
   rsync -avzn --delete \
     -e "ssh -i ~/.ssh/mykey2.pem -p 8022 -o IdentitiesOnly=yes" \
     --exclude ".git" --exclude "node_modules" --exclude "_tools" \
     --exclude ".DS_Store" --exclude "README.md" \
     ./site/ r3762884@www336.onamae.ne.jp:~/public_html/vcdesign.org/ | grep '^deleting'
   ```

   バージョン別フォルダへの切り替え（2026-12）で消えるのは、次のフォルダの中身だけのはず。転送ページは置かない方針なので、旧 URL は 404 になる。これ以外の `deleting` が出たら、サーバーにだけ置いたファイルなので、止めて確認する。

   ```text
   core/ decision/ examples/ ai/ migration/          （→ v2/ へ移動）
   en/core/ en/decision/ en/examples/ en/ai/ en/migration/
   legacy/ en/legacy/                                 （→ v1/、en/v1/ へ移動。PDF 2つを含む）
   ja/                                                （旧 URL の転送ページ）
   constitution/ reality-fit/ vc-ad/                  （転送ページ。vc-ad/ の PDF は v1/vc-ad/ へ移動）
   research/                                          （→ v1/research/ へ移動）
   en/constitution/ en/reality-fit/ en/vc-ad/
   ```

5. 本番のアップロードを実行する（上のスクリプト）。

## 3. アップロード後の確認

```bash
for u in / /en/ /value-continuity/ /tddd/ /projects/ /value-review/ /vms/ /vms/marketing/ /re-derivation-layer/ \
         /v2/ /v2/core/ /v2/decision/ /v2/examples/ /v2/ai/ /v2/migration/ /en/v2/ /en/v2/core/ \
         /v1/ /v1/v1/ /v1/boa/ /en/v1/ /v1/research/deepresearch-2026-01.pdf /assets/og-ja.png /sitemap.xml; do
  printf '%s %s\n' "$(curl -s -o /dev/null -w '%{http_code}' "https://vcdesign.org$u")" "$u"
done
# すべて 200 であること。
```

ブラウザでも、日本語トップ、英語トップ、スマートフォン表示を一度ずつ確かめる。

## 4. 戻し方

どちらかで戻す。

- **控えから戻す**（3 で取った tar を使う）

  ```bash
  ssh -i ~/.ssh/mykey2.pem -p 8022 -o IdentitiesOnly=yes r3762884@www336.onamae.ne.jp \
    'cd ~/public_html && mv vcdesign.org vcdesign.org.v2 && tar xzf ~/vcdesign-backup-YYYYMMDDHHMM.tgz'
  ```

- **git から戻す**：マージ直前のコミットを取り出して、同じ rsync を実行する。

  ```bash
  git switch --detach <マージコミット>^1
  # 上の rsync を実行
  git switch main
  ```

## 構成

転送ページは置かない。すべてのページは、トップ（日英）からリンクをたどって行けるようにする（CI が検査する）。

| 場所 | 内容 |
| --- | --- |
| `site/` | 日本語（ルート）。今の版のページ |
| `site/en/` | 英語。日本語と同じ構成 |
| `site/v2/`、`site/en/v2/` | 仕様 v2 の解説（参考資料） |
| `site/v1/`、`site/en/v1/` | 過去の資料（v1 以前。歴史的ドキュメントの注意書きが必須。CI で検査） |
| `site/assets/site.css` | 共通スタイル |
| `site/css/`、`site/en/css/` | 過去の資料（v1）のページが使う、以前からのスタイル |

新しいページを足すときは、日本語と英語の両方に同じパスで置く（CI が対応を検査する）。
v1 の語彙は、`v1/`、`v2/migration/`、`value-review/`、`vms/` の外では使わない（CI が検査する）。
