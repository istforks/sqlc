# sqlc: A SQL Compiler

![go](https://github.com/istforks/sqlc/workflows/go/badge.svg)
[![Go Report Card](https://goreportcard.com/badge/github.com/istforks/sqlc)](https://goreportcard.com/report/github.com/istforks/sqlc)

sqlc generates **type-safe code** from SQL. Here's how it works:

1. You write queries in SQL.
1. You run sqlc to generate code with type-safe interfaces to those queries.
1. You write application code that calls the generated code.

Check out [an interactive example](https://play.sqlc.dev/) to see it in action, and the [introductory blog post](https://conroy.org/introducing-sqlc) for the motivation behind sqlc.

## Overview

- [Documentation](https://docs.sqlc.dev)
- [Installation](https://docs.sqlc.dev/en/latest/overview/install.html)
- [Playground](https://play.sqlc.dev)
- [Website](https://sqlc.dev)
- [Downloads](https://downloads.sqlc.dev/)
- [Community](https://discord.gg/EcXzGe5SEs)

## Supported languages

- [sqlc-gen-go](https://github.com/istforks/sqlc-gen-go)
- [sqlc-gen-kotlin](https://github.com/istforks/sqlc-gen-kotlin)
- [sqlc-gen-python](https://github.com/istforks/sqlc-gen-python)
- [sqlc-gen-typescript](https://github.com/istforks/sqlc-gen-typescript)

Additional languages can be added via [plugins](https://docs.sqlc.dev/en/latest/reference/language-support.html#community-language-support).

## Prebuilt Linux fork tool preparation

The approved fork version is **v1.29.0-istforks.1**. The `tools` Docker target
installs that exact tagged module with the existing image's Go 1.24.2 compiler.
It retains **CGO=1** and static linkage: disabling CGO would select the different
WASI PostgreSQL parser. The executable reports the fork version, rather than the
upstream `v1.29.0` fallback. It exports `/sqlc` and `/build-info.txt`.

Manual dispatch of the existing `ci.yml` workflow prepares tools on native Linux
AMD64 and ARM64 runners, verifies their version, architecture and standalone
linkage, and retains archives plus SHA-256 checksums as workflow artifacts.
Preparation uses read-only repository permissions and performs no registry login,
image push or GitHub Release publication. Normal push/PR database-test and
vulnerability jobs are unchanged; the manual preparation path does not run them.

### Operator: prepare and download, without publishing

Run these in a **host terminal**, after the reviewed workflow/Dockerfile changes
are available on GitHub `main`. Existing GitHub CLI access is required. These
commands run the remote workflow; uncommitted local edits are not used.

```sh
gh workflow run ci.yml --repo istforks/sqlc --ref main
gh run list --repo istforks/sqlc --workflow ci.yml --event workflow_dispatch --limit 5
```

Use the matching run ID from the list in the following two commands:

```sh
gh run watch RUN_ID --repo istforks/sqlc --exit-status
gh run download RUN_ID --repo istforks/sqlc --pattern 'sqlc-v1.29.0-istforks.1-linux-*' --dir "$HOME/Downloads/sqlc-prebuilt"
```

The download contains one directory per architecture. For ARM64, verify and
extract on the host (use the corresponding `amd64` names for AMD64):

```sh
cd "$HOME/Downloads/sqlc-prebuilt/sqlc-v1.29.0-istforks.1-linux-arm64"
shasum -a 256 -c sqlc_v1.29.0-istforks.1_linux_arm64.tar.gz.sha256
tar -xzf sqlc_v1.29.0-istforks.1_linux_arm64.tar.gz
cat version.txt build-info.txt
```

These are **Linux executables**, not native macOS programs. Use the matching
architecture inside development containers. Actions artifacts have normal run
retention and are not permanent GitHub Releases or published GHCR images.
Publishing and consumer adoption require separate approval; this preparation
does not change consumer versions or replace their installations.

### Optional local build/export

From this repository's root, export the pinned tool for the Docker host's native
Linux architecture without publishing:

```sh
docker buildx build --target tools --output "type=local,dest=$HOME/Downloads/sqlc-tools-local" .
```

The first build needs the pinned compiler image and modules; later builds reuse
native Docker layers and Go cache mounts. Prefer the native CI jobs for both
architectures rather than emulating CGO compilation on an ARM Mac. A future
binary-only image can use the same `tools` target and `/sqlc` path. The default
Docker target remains the existing release image and its release helper.

## Sponsors

Development is possible thanks to our sponsors. If you would like to support sqlc,
please consider [sponsoring on GitHub](https://github.com/sponsors/kyleconroy).

<p align="center">
  <a href="https://riza.io?utm_source=sqlc+readme"><img width=400 src="https://sqlc.dev/sponsors/riza-readme.png" alt="Riza.io"></a>
</p>

<p align="center">
  <a href="https://coder.com?utm_source=sqlc+readme"><img width=200 src="https://sqlc.dev/sponsors/coder-readme.png" alt="Coder.com" /></a>
  <a href="https://mint.fun?utm_source=sqlc+readme"><img width=200 src="https://sqlc.dev/sponsors/mint-readme.png" alt="Mint.fun" /></a>
  <a href="https://mux.com?utm_source=sqlc+readme"><img width=200 src="https://sqlc.dev/sponsors/mux-readme.png" alt="Mux.com" /></a>
</p>

<p align="center">
  <a href="https://github.com/Cyberax">Cyberax</a> - 
  <a href="https://github.com/NaNuNaNu">NaNuNaNu</a> - 
  <a href="https://github.com/Stumble">Stumble</a> - 
  <a href="https://github.com/WestfalNamur">WestfalNamur</a> - 
  <a href="https://github.com/alecthomas">alecthomas</a> - 
  <a href="https://github.com/cameronnewman">cameronnewman</a> - 
  <a href="https://github.com/danielbprice">danielbprice</a> - 
  <a href="https://github.com/davherrmann">davherrmann</a> - 
  <a href="https://github.com/dvob">dvob</a> - 
  <a href="https://github.com/gilcrest">gilcrest</a> - 
  <a href="https://github.com/gzuidhof">gzuidhof</a> - 
  <a href="https://github.com/jeffreylo">jeffreylo</a> - 
  <a href="https://github.com/mmcloughlin">mmcloughlin</a> - 
  <a href="https://github.com/ryohei1216">ryohei1216</a> - 
  <a href="https://github.com/sgielen">sgielen</a>
</p>
