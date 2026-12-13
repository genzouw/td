# ネイティブ拡張は Ruby の ABI に依存するため、ビルド用と実行用のステージは同じベースイメージから作る
FROM ruby:4.0.10-slim AS base

RUN apt-get update \
  && apt-get upgrade -y \
  && apt-get clean \
  && rm -rf /var/cache/apt/archives/* /var/lib/apt/lists/*

FROM base AS builder

# td の版は Renovate (.github/renovate.json の customManagers) が更新する
ARG TD_VERSION=0.21.0

# yajl-ruby と msgpack のネイティブ拡張をコンパイルするため、C の標準ヘッダ (libc6-dev) も入れる。
# libc6-dev は gcc の Recommends で、--no-install-recommends では入らない。
RUN apt-get update \
  && apt-get -y install \
    --no-install-recommends \
    gcc \
    libc6-dev \
    make \
  && rm -rf /var/lib/apt/lists/*

RUN gem install td -v "${TD_VERSION}"

FROM base

LABEL maintainer "genzouw <genzouw@gmail.com>"

# コンパイラを実行用のイメージに残さないため、インストール済みの gem (GEM_HOME) だけをコピーする
COPY --from=builder /usr/local/bundle /usr/local/bundle

RUN groupadd --system --gid 1000 td \
  && useradd --system --uid 1000 --gid td --create-home --home-dir /home/td --shell /usr/sbin/nologin td \
  && mkdir -p /home/td/.td \
  && chown -R td:td /home/td/.td

USER td

VOLUME ["/home/td/.td"]

ENTRYPOINT ["td"]
