# Contributing to myks

Bug reports, documentation fixes and features are welcome. For anything larger
than a small fix, open an issue or a
[discussion](https://github.com/mykso/myks/discussions) first, so that we can
agree on the approach before you write the code.

## Development environment

The Nix flake provides every tool and puts `bin/` on `PATH`:

```shell
nix develop
```

Without Nix, install [Go](https://go.dev/) (the version in `go.mod`),
[Helm](https://helm.sh/) for the tests that render charts, and
[golangci-lint](https://golangci-lint.run/) for linting and formatting;
[Node.js](https://nodejs.org/) only to regenerate the CLI reference.

## Build, test, lint

```shell
go build -o bin/myks .
PATH="$PWD/bin:$PATH" go test -failfast -race ./...
golangci-lint run   # lint
golangci-lint fmt   # format: gofumpt and import order
```

The tests call the `myks` binary for the embedded tools, so it must be on
`PATH`. The example projects in [`examples/`](examples/README.md) double as
integration test fixtures: their `rendered/` directories are the expected
output. Do not edit them by hand; re-render them when a change is intended.

[AGENTS.md](AGENTS.md) describes the code layout and conventions in more detail.

## Pull requests

- Pull request titles follow
  [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`,
  `docs:`, …). Release notes and version numbers are generated from them.
- `feat`, `fix` and `perf` pull requests need a `## Release note` section in the
  description (see the
  [pull request template](.github/pull_request_template.md)): what a user
  notices, or "none". The release pull request collects these notes as the
  highlights of the release.
- CI runs lint and tests on every pull request; both must pass.
- Update the documentation in [`docs/src/content/docs/`](docs/src/content/docs/)
  together with the behavior it describes. Pages under `reference/cli/` are
  generated: run `npm run refgen` in `docs/` after changing a command's
  help.

## Releases

[release-please](https://github.com/googleapis/release-please) keeps a release
pull request open with the changes since the last release. Merging it tags the
release; goreleaser then builds the binaries, packages and container images, and
publishes them to GitHub Releases, the container registry and the Homebrew tap.
The release pull request additionally requires a successful goreleaser build.
