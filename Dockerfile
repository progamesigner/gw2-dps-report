FROM rust:1.73 AS builder

RUN USER=root cargo new --bin --name gw2-dps-report /build

WORKDIR /build

COPY Cargo.* ./

RUN cargo build --release && \
    rm src/*.rs

COPY src/ ./src/

RUN rm ./target/release/deps/gw2* && \
    cargo build --release

FROM rust:1.100.1-bookworm AS licenses

ARG CARGO_BUILD_JOBS=3
ARG RAYON_NUM_THREADS=3

WORKDIR /build

RUN cargo install cargo-about --version 0.9.3 --features cli --locked

COPY LICENSE LICENSE-MIT /licenses/
COPY Cargo.* about.toml about.hbs LICENSE ./
COPY src/ ./src/
COPY --from=builder /usr/local/rustup/toolchains/1.73.0-x86_64-unknown-linux-gnu/share/doc/rust/ /licenses/rust/
RUN cargo about generate --locked --fail --target x86_64-unknown-linux-gnu -o /licenses/THIRD_PARTY_LICENSES.txt about.hbs && \
    mkdir -p /licenses/source && cp -R src Cargo.* /usr/local/cargo/registry/src/*/mktemp-* /licenses/source/ && \
    cd /usr/local/cargo/registry/src/* && \
    find . -iname 'NOTICE*' -exec cp --parents {} /licenses/ \;

FROM alpine AS jq

ENV JQ_VERSION=1.6

RUN apk update && \
    apk add --no-cache \
        ca-certificates \
        curl && \
    curl -o /tmp/jq-linux64 -L https://github.com/stedolan/jq/releases/download/jq-${JQ_VERSION}/jq-linux64 && \
    cp /tmp/jq-linux64 /bin/jq && \
    chmod +x /bin/jq && \
    rm -f /tmp/jq-linux64

RUN mkdir -p /licenses/jq && \
    curl -fsSL "https://github.com/jqlang/jq/releases/download/jq-${JQ_VERSION}/jq-${JQ_VERSION}.tar.gz" -o /tmp/jq-source.tar.gz && \
    tar -xzOf /tmp/jq-source.tar.gz "jq-${JQ_VERSION}/COPYING" > /licenses/jq/COPYING && \
    tar -xzOf /tmp/jq-source.tar.gz "jq-${JQ_VERSION}/modules/oniguruma/COPYING" > /licenses/jq/oniguruma-COPYING

FROM alpine AS parser

ARG ELITE_INSIGHTS_VERSION=v3.22.0.0

RUN apk update && \
    apk add --no-cache \
        ca-certificates \
        curl \
        zip

WORKDIR /build

RUN curl -o ./GW2EICLI.zip -L https://github.com/baaron4/GW2-Elite-Insights-Parser/releases/download/${ELITE_INSIGHTS_VERSION}/GW2EICLI.zip && \
    unzip ./GW2EICLI.zip && \
    rm -rf ./GW2EICLI.zip

RUN mkdir -p /licenses/GW2EI /licenses/nuget

ADD --chmod=0644 https://raw.githubusercontent.com/baaron4/GW2-Elite-Insights-Parser/${ELITE_INSIGHTS_VERSION}/LICENSE /licenses/GW2EI/LICENSE
ADD --chmod=0644 https://raw.githubusercontent.com/Discord-Net/Discord.Net/3.11.0/LICENSE /licenses/nuget/Discord.Net-3.11.0-LICENSE
ADD --chmod=0644 https://raw.githubusercontent.com/dotnet/reactive/bd863b10b0770575426664c698c0d4030501bba3/LICENSE /licenses/nuget/System.Interactive.Async-System.Linq.Async-5.0.0-LICENSE
ADD --chmod=0644 https://raw.githubusercontent.com/JamesNK/Newtonsoft.Json/13.0.2/LICENSE.md /licenses/nuget/Newtonsoft.Json-13.0.2-LICENSE.md
RUN for package in system.configuration.configurationmanager/8.0.1 system.diagnostics.eventlog/8.0.1 system.security.cryptography.protecteddata/8.0.0; do \
        name=${package%/*}; version=${package#*/}; \
        mkdir -p "/licenses/nuget/$package" && \
        curl -fsSL "https://api.nuget.org/v3-flatcontainer/$package/$name.$version.nupkg" -o /tmp/nuget.zip && \
        unzip -p /tmp/nuget.zip LICENSE.TXT > "/licenses/nuget/$package/LICENSE.TXT" && \
        unzip -p /tmp/nuget.zip THIRD-PARTY-NOTICES.TXT > "/licenses/nuget/$package/THIRD-PARTY-NOTICES.TXT" || exit 1; \
    done

FROM mcr.microsoft.com/dotnet/runtime:8.0-bookworm-slim

RUN mkdir -p /licenses/dotnet /root/.local/share && \
    cp /usr/share/dotnet/LICENSE.txt /usr/share/dotnet/ThirdPartyNotices.txt /licenses/dotnet/

ENV EVTC_PARSER_PATH=/bin/parser
ENV FILE_BASE_PATH=/files
ENV SERVER_FILE_PATH=/srv/gw2-dps-report
ENV SERVER_LISTEN_ADDR=0.0.0.0
ENV SERVER_LISTEN_PORT=80

WORKDIR /GW2EI

COPY --from=licenses /licenses /licenses
COPY --from=jq /licenses /licenses
COPY --from=parser /licenses /licenses
COPY --from=jq /bin/jq /bin/jq
COPY --from=parser /build /GW2EI
COPY --from=builder /build/target/release/gw2-dps-report /bin/gw2-dps-report
COPY --from=builder /build/target/release/clean /bin/gw2-dps-clean
COPY res/ /srv/gw2-dps-report/
COPY settings.conf /GW2EI/settings.conf
COPY parser.sh /bin/parser

VOLUME ["/files"]

EXPOSE 80

ENTRYPOINT ["/bin/gw2-dps-report"]
