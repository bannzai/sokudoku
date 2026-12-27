# AGENTS.md

日本語・英語の文章を 1 語 (日本語は文節) ずつ同じ位置へ表示して速く読む RSVP 速読リーダー。機能は `documents/PROJECT.md`、仮説・判定基準・決めたことは `documents/DIRECTION.md`、技術方針は `documents/adr/0001-static-export-on-github-pages.md`、特許・権利上の制約は `documents/adr/0002-avoid-patented-features-and-drm-import.md`、`ios/` の iOS アプリの方針は `documents/adr/0006-ios-native-app-with-on-device-mecab.md` を正とする。

main へのマージだけでは本番に配布しない。公開用の tag (`date '+%Y%m.%d.%H%M%S'` の日時に末尾を付けた形) を `origin/main` のコミットに付けて push した時に、`.web` の tag (例: `202612.21.163000.web`) で `deploy.yml` が https://bannzai.github.io/sokudoku/ へ、`.server` の tag (例: `202612.21.163000.server`) で `deploy-worker.yml` が `worker/` の Cloudflare Worker を配布する。巻き戻しは `gh workflow run <workflow> --ref <前の tag>`。tag を付けてよい条件は `~/.claude/documents/rules/prod-deploy-by-release-tag.md` に従う。

## 不変条件

- 読み込んだ本文をサーバー・外部サービスへ送らない、保存しない。処理はすべてブラウザ内 (iOS アプリは端末内) で行う (ADR 0001・0006)
  - 例外: URL からの取り込みだけは、ページの URL を `worker/` の Cloudflare Worker へ送り、Worker が公開ページの取得と本文の抽出を行う。Worker は URL・本文を保存・記録しない (ADR 0004)。iOS アプリの URL の入力と共有シートから受けたページの URL も同じ Worker へ URL だけを送る (ADR 0006)
  - 例外: URL からの取り込みの本文 (公開ページの本文) だけは、Worker の中で Cloudflare Workers AI に段落ごとの区切りを問い合わせる。Worker は本文・LLM の応答を保存・記録せず、フロントは区切りの位置だけを localStorage に保存する。貼り付け・ファイルの本文は LLM に送らない (ADR 0005)
- 文節 (単語) は中央揃えで表示する。ORP を定位置に揃える配置・特定の 1 文字の色付け・文節の中の文字を位置で変える見た目を作らない (ADR 0002)
- 再生中に全文を出さない。全文と現在位置のハイライトは停止中だけ出す。本・記事の一覧を表示したまま再生しない (ADR 0002)
- 固有名詞・人物名で表示時間を延ばさない。間をとるのは句読点だけにする (ADR 0002)
- 理解度クイズ・訓練コース・視線/カメラ/生体情報・読み上げ音声との連動・DRM 付き書籍の取り込みを作らない (ADR 0002)

## 検証方法

ビルド・テスト・Simulator・ブラウザをどのマシンで動かすかは、このリポジトリでは決めず、ユーザー設定 (`~/.claude/CLAUDE.md` と、verify skill `~/.claude/skills/verify/SKILL.md` の「実行場所の判定」、ios-simulator skill `~/.claude/skills/ios-simulator/SKILL.md` の Phase 1、agent-browser skill `~/.claude/skills/agent-browser/SKILL.md` の「ローカル / リモート (webtunnel) の使い分け」) に従う (`documents/adr/0007-follow-user-settings-for-where-to-build-and-verify.md`)。下は、このリポジトリに固有の入口だけを書く。

| 対象 | 方法 |
| --- | --- |
| lint / 型検査 / テスト / ビルド | `make setup` → `make check`。PR では `ci.yml` が同じコマンドを流す |
| ブラウザでの動作確認 | 手元のブラウザで見る時は `make web` (ポート 3000 の空きを確かめて起動し、http://localhost:3000/sokudoku/ を開く。Worker の CORS 許可元が 3000 だけのため、別のポートでは URL からの取り込みが拒否される)。webtunnel skill (`~/.claude/skills/webtunnel/SKILL.md`。GitHub Actions の Linux runner 上の Chromium) を使う時: caller workflow は `browser-session.yml` で、runner 上で dev サーバも起動する。`WEBTUNNEL_REPO=bannzai/sokudoku` と `--ref <ブランチ>` で PR のコードを開き、dev サーバの URL は http://127.0.0.1:3000/sokudoku/ 。UI の変更はスクリーンショットを Read して目視確認してから完了報告する (HTTP 200 やビルド成功で表示を判断しない) |
| iOS アプリ | `make test-ios` (SokudokuCore の `swift test`) と `make build-ios`。`ios/` を変えた PR では `ios.yml` が同じコマンドを流す。手元の Simulator で画面を確かめる時は、`make ios` でプロジェクト固有のシミュレータに入れて起動し、スクリーンショットで確かめる |
| 公開後の確認 | https://bannzai.github.io/sokudoku/ をブラウザで開く |
| 公開後の利用状況の分析 | `/cloudflare-web-analytics-report` (設定は `.claude/cloudflare-web-analytics.json`) で Cloudflare Web Analytics の日別の訪問数・人気ページを読む |

`make` の target: `setup` (依存の導入) / `dev` (http://localhost:3000/sokudoku/) / `web` (`dev` と同じサーバーを起動し、http://localhost:3000/sokudoku/ をブラウザで開く。引数なしの `make` で実行される。人が手で動作確認するための入口で、検査・テストは含めない) / `lint` / `typecheck` / `test` / `build-web` (`out/` へ静的書き出し) / `typecheck-worker`・`test-worker` (`worker/` の Worker) / `test-scripts` (`scripts/` の shell スクリプトのテスト) / `check` (lint・typecheck・test・build-web・typecheck-worker・test-worker・test-scripts) / `verify` (`check` と同じ) / `ios-project` (`ios/project.yml` から xcodegen で Xcode プロジェクトを生成) / `test-ios` / `build-ios` / `ios` (sim-boot のシミュレータへ入れて起動)

`worker/` の Worker は、vitest の単体テスト (`make test-worker`) と、`.server` の tag の push で `deploy-worker.yml` が行う配信で確かめる。

<!-- ai-review-config begin -->
<!--
このブロックは自動生成です。直接編集せず、テンプレートを更新してから再生成してください。
内容は AI コードレビュー時の挙動指示であり、コードベース自体への規約ではありません。
-->

## レビュー時の応答スタイル

- 応答は日本語で行う

## レビュー範囲外

以下は自動レビューで指摘しない (別の検出経路があるため):

- コンパイルエラー・型エラー (ローカル/CI のビルドで検出される)
- Lint/フォーマット違反 (リンター・フォーマッターで検出される)
<!-- ai-review-config end -->
