#!/usr/bin/env bash
# ビルドした td のイメージを実際に動かして確かめる。
# 使い方: bash tests/smoke.sh <イメージ>
# 実行する platform は、環境変数 DOCKER_DEFAULT_PLATFORM で指定する。
set -euo pipefail

image="${1:?使い方: bash tests/smoke.sh <イメージ>}"

echo "== td --version"
docker run --rm "${image}" --version

echo "== root 以外のユーザーで動く"
uid=$(docker run --rm --entrypoint id "${image}" -u)
if [ "${uid}" = 0 ]; then
  echo "::error::イメージが root で動いている"
  exit 1
fi

# td --version はネイティブ拡張を読み込まないため、実行用のステージにコピーした拡張が読み込めるかを別に確かめる
echo "== ネイティブ拡張 (yajl-ruby / msgpack) を読み込める"
docker run --rm --entrypoint ruby "${image}" -e 'require "yajl"; require "msgpack"'

# td --version はサブコマンドのコードと、サブコマンドが使うライブラリを読み込む前に終わるため、別に読み込んで確かめる
echo "== サブコマンドと依存ライブラリを読み込める"
docker run --rm --entrypoint ruby "${image}" -e '
  require "td-client"
  # td/command/list.rb は optparse を自分で require せず、呼び出し元の runner.rb の require を前提にしている
  require "optparse"
  dir = Gem::Specification.find_by_name("td").full_gem_path
  files = Dir.glob(File.join(dir, "lib/td/**/*.rb")).sort
  abort "td のコードが見つからない: #{dir}" if files.empty?
  files.each { |f| require f }
  %w[td-logger zip hirb parallel ruby-progressbar csv rexml/document].each { |n| require n }
  # td-client は httpclient などを API#initialize の中で require するため、インスタンスを作って読み込ませる
  TreasureData::Client.new("dummy")
'

echo "== 実行用のイメージに gcc / make が無い"
# /bin/sh (dash) の command -v は最初の引数しか調べないため、1 つずつ調べる
# shellcheck disable=SC2016 # $c はコンテナの中で展開する
found=$(docker run --rm --entrypoint sh "${image}" -c 'for c in gcc make; do command -v "$c" || true; done')
if [ -n "${found}" ]; then
  echo "::error::実行用のイメージに gcc / make が残っている: ${found}"
  exit 1
fi

echo "ok"
