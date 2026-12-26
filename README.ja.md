# VCDesign

**AIと人が動く仕組みのための、5つの設計原則**

ECサイト、設備の保全、AIへの業務の委任。仕組みは、作ったときより、動かしたあとに壊れます。
引き渡しの隙間、止まっていても気づかれない監視、誰も引き受けていない約束。

VCDesign（Value Continuity Design）は、設計を受け入れる前に、それを見つけるための原則です。業務システムにも、設備にも、組織にも使えます。
「どう作るか」ではなく、作られた後の価値を、時間の中でどう守るかを扱います。

1. 原則は止める
2. 公開した責任プールに入れたら、進んでいい
3. プールは、決めた周期で目的に戻す
4. 自分で閉じない目的は、受諾を得て他のループへ渡す
5. 渡せないものは、自分のプールに残す

## 読む

- **[vcdesign.org](https://vcdesign.org/)** — 本文。何か、なぜ必要か、どう使うか、5つの設計原則と言葉の意味（[英語版](https://vcdesign.org/en/)）
- **[設計レビューの観点](https://vcdesign.org/use/)** — なぜ効くのか。設計書や数行の説明と一緒にAIに貼るだけで始められる依頼文
- **[AIエージェントにどこまで任せるか](https://vcdesign.org/ai-agents/)** — 任せる前に決める5つのこと。権限、引き継ぎ、残る責任
- **[事例](https://vcdesign.org/examples/)** — ECサイト、設備保全、AIエージェント、経費、障害対応の5つの流れに当てはめた例と、そこから見えたこと
- **[系譜](https://vcdesign.org/lineage/)** — 止められない現場での約20年が、仕様を経て、この5つの原則になるまで
- **[Value Continuity](https://vcdesign.org/value-continuity/)** — VCDesign のもとになる思想（[正本](https://github.com/value-continuity/value-continuity)）
- **[関連プロジェクト](https://vcdesign.org/projects/)** — VC-AD、TDDD など、VCDesign の周りにある実践

## このリポジトリにあるもの

| 場所 | 中身 |
| --- | --- |
| [site/](site/) | vcdesign.org の原稿（日本語がルート、英語は `site/en/`）。静的な HTML で、ビルドはありません |
| [archive/v2/](archive/v2/) | 仕様 v2（YAML）。参考として残しており、今後は更新しません。タグ [`spec-v2`](https://github.com/VCDesign-org/vcdesign/tree/spec-v2) にも固定しています |
| [scripts/](scripts/)、[deploy/](deploy/)、[.github/](.github/) | 検査と反映。`main` の `site/` が変わると、GitHub Actions が検査してから公開します（[DEPLOY.md](DEPLOY.md)） |

サイトを手元で見るには `python3 -m http.server -d site 8000`、検査は `bash .github/scripts/validate_docs.sh` です。

## ステータス

VCDesign は上の5つの設計原則で完成としました。
`archive/v2/` の仕様（v2）は参考資料です。それ以前の資料（v1）はサイトにあります。

## ライセンス

このリポジトリは **MIT License** です。[LICENSE](LICENSE) を参照してください。
VCDesign のもとになる Value Continuity は、それ自身のリポジトリで CC BY 4.0 として公開されています。
