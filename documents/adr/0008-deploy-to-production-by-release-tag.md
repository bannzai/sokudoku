# 0008. 本番への配布は、main へのマージではなく公開用の tag を付けた時に行う

## Status
Accepted (2026-12-27)。[0001](0001-static-export-on-github-pages.md) の Consequences のうち、main へのマージで自動配布される項だけを置き換える

## Context
- `deploy.yml` (Web) と `deploy-worker.yml` (URL から本文を取り出す Cloudflare Worker) は main への push で本番に配布していて、マージの判断がそのまま公開の判断になっていた。公開した内容は、取り消しても見た人に届いた後になる
- owner は 2026-12-21 に、どのプロダクトでも本番への配布は公開用の tag を付けた時だけにすると決めた ( https://github.com/bannzai/castle/issues/4647#issuecomment-7904813894 )。このリポジトリへの適用は https://github.com/bannzai/sokudoku/issues/77

## Decision
- Web は末尾が `.web` の tag (例: `202612.21.163000.web`)、Worker は末尾が `.server` の tag (例: `202612.21.163000.server`) の push で配布する。main へのマージでは配布しない
- 配布の前に `scripts/check-release-ref.sh` で、実行の ref がその形の tag であることと、tag のコミットが `origin/main` に含まれることを確かめる
- 巻き戻しは、前の tag を指定した手動の起動 (`gh workflow run <workflow> --ref <前の tag>`) で行う。tag でない ref の手動の起動は配布しない
- GitHub の environment `github-pages` は、`main` に加えて `.web` の tag からの配布を許す

## Consequences
- 公開の時期をマージと別に選べる。マージした変更は、tag を付けるまで利用者に届かない
- `worker/` を変えていない `.server` の tag でも Worker を配布し直す (tag の push では `paths` の絞り込みが評価されないため。 https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax )
- この決定より前のコミットに公開用の tag を付けても配布は始まらない。tag の push で動くのは tag のコミットにある workflow の定義で、そのコミットの 2 つの workflow は main への push だけを契機にしているため。tag はこの決定を入れたコミットより後の main のコミットに付け、巻き戻し先もその範囲の tag から選ぶ
- 0001 の本文は書き換えず、0001 の Status に置き換えた項を 1 行で書いた
