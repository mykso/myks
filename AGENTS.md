# AGENTS.md — myks

## Project Overview

**myks** (Manage my yaml for Kubernetes simply) is a Go CLI tool for managing
Kubernetes application configurations across multiple clusters. It orchestrates
Carvel tools (vendir, ytt, kbld) for downloading sources, templating YAML,
resolving images, and generating ArgoCD resources.

## Quick Reference

The Nix flake's dev shell (`nix develop`, or direnv) provides Go, golangci-lint,
helm, goreleaser and Node, and puts `bin/` on `PATH`.

```bash
go build -o bin/myks .           # Build
go test -failfast -race ./...    # Test (needs bin/myks on PATH: build first)
golangci-lint run                # Lint (includes go vet and gosec)
golangci-lint fmt                # Format (gofumpt, gci import order)
(cd docs && npm run refgen)      # Regenerate the CLI reference pages
```

## Project Structure

```
cmd/                    CLI commands (cobra). Entry points for render, init, cleanup, smart-mode, etc.
cmd/embedded/           Embedded vendir/ytt/kbld tool runners
internal/myks/          Core logic: Globe, Environment, Application, rendering, sync, plugins
docs/                   Docs site (docs-kit): pages in docs/src/content/docs/, design docs and ADRs beside them
examples/               Example projects and integration test fixtures
testData/               Test fixtures
```

## Architecture

- **Globe**: Top-level container holding all environments and global config
- **Environment**: Represents a Kubernetes cluster with its configuration
- **Application**: Deployable unit in an environment, linked to a Prototype
- **Prototype**: Reusable template (Helm charts, ytt overlays, static YAML)

**Rendering pipeline**: Sync (vendir) → Helm render → ytt transform → kbld image
resolution → ArgoCD generation

## Code Conventions

- **Formatting**: `golangci-lint fmt` (gofumpt, gci)
- **Linting**: `golangci-lint` (config in `.golangci.yml`)
- **Logging**: `zerolog` with structured fields. Use appropriate levels
  (trace/debug/info/warn/error)
- **Errors**: Always check and propagate. Wrap with context via `fmt.Errorf`
- **Concurrency**: `golang.org/x/sync` utilities. All code must pass
  `go test -race`
- **Testing**: Table-driven tests with `testify`. Tests live alongside source as
  `*_test.go`
- **Struct defaults**: Use `creasty/defaults` tags
- **Pull request titles**: Conventional Commits, checked by CI; pull requests
  are squash-merged, so the title becomes the commit message
- **Pull request descriptions**: `feat`, `fix` and `perf` pull requests carry a
  `## Release note` section, written as in `.github/pull_request_template.md`.
  CI checks it, and the release highlights are assembled from these sections
  (`tools/release-highlights`).

## Testing

Tests require the built binary on PATH (the dev shell adds `bin/`):

```bash
go build -o bin/myks .
go test -failfast -race ./...
go test -race ./internal/myks -run TestSpecificTest
```

Test fixtures are in `testData/`. Integration test fixtures are in
`examples/integration-tests/`.

## Key Dependencies

| Dependency                  | Purpose                  |
| --------------------------- | ------------------------ |
| cobra                       | CLI framework            |
| viper                       | Configuration management |
| zerolog                     | Structured logging       |
| vendir (embedded)           | External source sync     |
| ytt (embedded, custom fork) | YAML templating          |
| kbld (embedded)             | Image resolution         |
| testify                     | Test assertions          |

## CI/CD

- **PR**: lint + test + Docker build; an autofix job refreshes the flake's
  `vendorHash` and the CLI reference pages and commits them
- **Release**: release-please + goreleaser (multi-platform binaries, Docker,
  packages)
- golangci-lint in CI is the one from `flake.lock`'s nixpkgs, as in the dev shell;
  `flake-update.yml` opens a weekly `flake.lock` update PR (zebradil/nix-ci)

## Common Pitfalls

- Don't call external ytt/vendir/kbld — use embedded versions
- Don't modify `examples/*/rendered/` — these are generated outputs
- The `.myks/` directory is a service/cache directory — respect its structure
- `go.mod` has `replace` directives for custom Carvel forks — don't remove them

## Code research and editing

Use Serena tools for code research and editing tasks if Serena MCP is available.
Check which code introspection and editing tools are available and use them
appropriately to reduce context usage.

## Agent skills

### Issue tracker

Issues live as GitHub issues in `mykso/myks`, managed via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default five-role vocabulary, label string equals role name. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: root `GLOSSARY.md` + `docs/adr/`. See `docs/agents/domain.md`.
