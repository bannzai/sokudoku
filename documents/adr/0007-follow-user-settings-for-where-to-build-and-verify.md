# 0007. ビルドと動作確認をどのマシンで行うかは、このリポジトリで決めず、ユーザー設定に従う

## Status
Accepted (2026-12-19)。[0006](0006-ios-native-app-with-on-device-mecab.md) の Consequences のうち、iOS のビルド・テストを確かめる場所の項だけを置き換える

## Context
- AGENTS.md の「検証方法」は、ビルド・テスト・ブラウザでの動作確認を外部マシン (GitHub Actions の Linux runner、iOS アプリは macOS runner、private なら Devin) に任せ、手元の Mac の負荷を避けると決めていた。0006 の Consequences も、iOS のビルド・テストを `.github/workflows/ios.yml` の macOS runner で確かめると書いていた。どちらも、手元の Mac の負荷と、public のリポジトリなので GitHub Actions の runner を使えること以外の理由は書かれていない
- owner は全リポジトリ共通の設定 (`~/.claude/` の CLAUDE.md・rule・skill。以下「ユーザー設定」) で実行場所を決めており、2026-12-16 に iOS の動作確認とビルド・テストは手元の Mac、家の予備の Mac の順に先に使うと変えた (castle の ADR 0163)。リポジトリに古い決まりが残っていた別のリポジトリ (bannzai/kingram) では、agent が古い方に従って GitHub の macOS runner を待ち続け、作業が何時間も遅れた
- owner は 2026-12-19 に「各リポジトリで、ユーザー設定と違うmacOSのポリシーが書いてある場合は削除。特別な理由がある場合はそのまま」「このリポジトリでもユーザー設定を優先すること」と指示した ( https://github.com/bannzai/castle/issues/4575 )

## Decision
- ビルド・テスト・Simulator・ブラウザをどのマシンで動かすかを、このリポジトリの文書で決めない。ユーザー設定 (`~/.claude/CLAUDE.md`、verify skill の「実行場所の判定」、ios-simulator skill の Phase 1、agent-browser skill の「ローカル / リモート (webtunnel) の使い分け」) に従う
- AGENTS.md の「検証方法」には、このリポジトリに固有の入口 (`make` の target、`ci.yml`・`ios.yml`・`browser-session.yml`、webtunnel で開く URL) だけを書く

## Consequences
- ユーザー設定が変わった時に、このリポジトリの文書を直さなくても新しい決まりが効く
- 0006 の本文は書き換えず、Status に置き換えた項を 1 行で書いた
