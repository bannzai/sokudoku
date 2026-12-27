#!/bin/bash
# 本番に配布してよい ref かを、配布の前に確かめるスクリプト。
# GitHub Actions の配布の workflow (deploy.yml・deploy-worker.yml) が、配布より前の step で呼ぶ。
# 次のどれかに当たれば exit 1 で終わり、配布の step に進ませない。
#   - 実行の ref が、引数の末尾を持つ公開用の tag (例: 202612.21.163000.web) でない
#     (workflow_dispatch でブランチや別の形の tag を指定した実行は、本番に配布しない)
#   - origin/main を取り直せない (含まれるかを確かめられないコミットを本番に出さない)
#   - tag のコミットが origin/main に含まれない
#     (main に入っていないコミットを本番に出さない)
# 引数が web・server でない時と、下の環境変数のどれかが空の時は exit 2 で終わる。
# origin/main を取り直すだけで、ほかは何も書き換えないので何度実行してもよい。
#
# 使い方 (workflow の中。checkout は fetch-depth: 0 にしておく):
#   bash scripts/check-release-ref.sh <web|server>
# 読む環境変数 (GitHub Actions が設定する):
#   GITHUB_REF_TYPE  … "tag" か "branch"
#   GITHUB_REF_NAME  … tag 名かブランチ名
#   GITHUB_SHA       … 実行するコミット
# 手元で試す時は、上の 3 つを自分で渡して Git リポジトリの中で実行する。
set -euo pipefail

suffix="${1:-}"
if [[ "$suffix" != "web" && "$suffix" != "server" ]]; then
  echo "使い方: bash scripts/check-release-ref.sh <web|server>" >&2
  exit 2
fi

for name in GITHUB_REF_TYPE GITHUB_REF_NAME GITHUB_SHA; do
  if [[ -z "${!name:-}" ]]; then
    echo "::error::環境変数 ${name} が要る" >&2
    exit 2
  fi
done

if [[ "$GITHUB_REF_TYPE" != "tag" || ! "$GITHUB_REF_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.${suffix}$ ]]; then
  echo "::error::本番に配布するのは末尾が .${suffix} の tag (例: 202612.21.163000.${suffix}) だけ。今の ref は ${GITHUB_REF_TYPE} の ${GITHUB_REF_NAME}"
  exit 1
fi

# tag の push で checkout した時、origin/main が手元に無い・古い場合があるため取り直す
if ! git fetch --no-tags origin +refs/heads/main:refs/remotes/origin/main; then
  echo "::error::origin/main を取り直せなかったため、tag のコミットが main に含まれるかを確かめられない。配布しない"
  exit 1
fi

if ! git merge-base --is-ancestor "$GITHUB_SHA" origin/main; then
  echo "::error::tag ${GITHUB_REF_NAME} のコミット ${GITHUB_SHA} が origin/main に含まれないため配布しない"
  exit 1
fi

echo "tag ${GITHUB_REF_NAME} (${GITHUB_SHA}) は origin/main に含まれる"
