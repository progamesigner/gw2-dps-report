# Guild Wars 2 DPS Report

![License](https://img.shields.io/github/license/progamesigner/gw2-dps-report.svg)
[![Discord](https://img.shields.io/badge/chat-Discord-7289DA.svg)](https://discord.gg/xsSWwn3)
[![Buy Me A Coffee](https://img.shields.io/badge/donate-Buy%20Me%20A%20Coffee-FF813F.svg)](https://buymeacoff.ee/progamesigner)

Upload arcdps logs and send to Discord automatically.

## Getting Started

### Development

Cargo makes everything simple.

```
cargo run --bin gw2-dps-report
```

Cargo would install dependencies, build debug executable, and the server is up.

### Deployment

Deploy service with Docker.

```
docker run -d \
   -e UPLOAD_ACCESS_TOKEN=<YOUR_SECRET_TOKEN> \
   ghcr.io/progamesigner/gw2-dps-report:latest
```

Clean files generated 14 days ago.
```
docker exec gw2-dps-report gw2-dps-clean
```

After checks pass, each push to `master` publishes an image with a single tag,
`sha-<short>`, where `<short>` is the first seven characters of the commit SHA.

Push a `v<version>` tag that exactly matches `Cargo.toml` after the same commit's
`master` publish workflow succeeds. The release workflow verifies the image's full
commit SHA and promotes its existing digest without rebuilding. Stable releases
publish full, minor, major (except `0`), and `latest` tags without the `v` prefix.
Prereleases such as `v1.2.3-rc.1` publish only the full version tag. The workflow
then creates the GitHub Release automatically.

### Built With

 * [Rust](https://www.rust-lang.org)
    * [futures](http://rust-lang-nursery.github.io/futures-rs)
    * [hyper](https://hyper.rs)
    * [mktemp](https://crates.io/crates/mktemp)
 * [Docker](https://www.docker.com)
 * [Elite Insights](https://github.com/baaron4/GW2-Elite-Insights-Parser)
    * [arcdps](https://www.deltaconnected.com/arcdps)
 * [Bulma](https://bulma.io)
 * [DropzoneJS](https://www.dropzonejs.com)

## License

This project’s [original source code](https://github.com/progamesigner/gw2-dps-report) is licensed under the [Mozilla Public License 2.0 (MPL-2.0)](LICENSE). Third-party software, fonts, game content, data and other assets remain subject to their own terms.

The image includes project and bundled component licenses in `/licenses`, with the MPL source in `/licenses/source`.

The [MIT license](LICENSE-MIT) remains in effect for [code previously distributed under it](https://github.com/progamesigner/gw2-dps-report/tree/f09f5827a76cff9fa0d8044111cd385817b00f96).

![Repobeats Analytics](https://repobeats.axiom.co/api/embed/5fb08d2b886719c3014928b8c9d422f75510cf8b.svg "Repobeats Analytics")
