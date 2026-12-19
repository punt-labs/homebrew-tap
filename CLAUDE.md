# homebrew-tap

The Punt Labs Homebrew tap. Distributes pre-built binaries for the Go-based tools (`ethos`, `mcp-proxy`, `quarry`) that ship as platform binaries via GitHub Releases. Users install with `brew tap punt-labs/tap && brew install <name>`.

## Standards

This project follows [Punt Labs standards](https://github.com/punt-labs/punt-kit). When this CLAUDE.md conflicts with punt-kit standards, this file wins (most specific wins).

## What This Repo Does

A Homebrew tap is a Git repository containing Ruby formula files. Each formula:

- Names the tool, version, homepage, and license
- Declares per-platform binary URLs (darwin/arm64, darwin/amd64, linux/arm64, linux/amd64)
- Pins each URL to a SHA-256 checksum
- Installs the binary into the Cellar

The formula is updated whenever the upstream tool publishes a new GitHub Release. The user-facing experience is `brew upgrade`.

## Quality Gates

```bash
brew audit --tap=punt-labs/tap          # Audit all formulae in this tap
brew install --build-from-source Formula/<name>.rb   # Local install test
brew test <name>                                      # Run formula's test block
```

A formula change is not ready to merge until `brew audit` is clean and `brew install --build-from-source` succeeds on the local platform.

## Formula Conventions

- **Versioning**: the formula's effective version matches the upstream Git tag. Prefer Homebrew's URL inference (`/v1.2.3/` → version `1.2.3`); declare `version` only when inference fails, since redundant declarations fail audit.
- **URL pattern**: use the upstream release's actual asset names. Archive releases use `https://github.com/punt-labs/<repo>/releases/download/v<version>/<binary>-<os>-<arch>.tar.gz`. Ethos publishes bare binaries, so its URLs end in `ethos-<os>-<arch>` without an archive suffix.
- **SHA-256**: copy from the upstream release's `checksums.txt`. Never compute locally — the canonical digest is the one published with the release.
- **License**: matches upstream (typically MIT).
- **Test block**: minimum is `system "#{bin}/<binary>", "version"` returning successfully.
- **Caveats**: only when there is a real one (e.g., a daemon needing `brew services start`). Do not use caveats as marketing.

## Update Workflow

When an upstream tool ships a new release:

1. Pull the release's `checksums.txt` from GitHub.
2. Update `Formula/<name>.rb`: bump `version`, update each platform URL, paste each platform's SHA-256.
3. Run `brew audit Formula/<name>.rb` and `brew install --build-from-source Formula/<name>.rb`.
4. Update `CHANGELOG.md` under `## [Unreleased]` with the formula change.
5. Open a PR. Wait for CI; merge after green.

## Documentation Discipline

- **CHANGELOG.md** — every formula change gets an entry under `## [Unreleased]` with the format `<tool>: bump to vX.Y.Z`. Categories: Added (new formula), Changed (version bump), Removed.
- **README.md** — update the install instructions if a new tool is tapped or the install path changes.

## Pre-PR Checklist

- [ ] `brew audit --tap=punt-labs/tap` is clean
- [ ] `brew install --build-from-source` succeeds for every platform you can test (at minimum the local one)
- [ ] CHANGELOG entry under `## [Unreleased]`
- [ ] Per-platform SHA-256 values match the upstream `checksums.txt`

## Code Review Flow

PR review follows punt-kit/standards/pr-review.md: local review (Qodo's
`start-pre-pr-review` on the Qodo MCP server, never the `qodo` CLI, +
silent-failure-hunter + code-reviewer) before the PR, then Qodo and Bugbot
once at open, at most two rounds, Copilot only on request.

1. **Run local review** — Qodo's `start-pre-pr-review` (Qodo MCP server) +
   silent-failure-hunter + code-reviewer on the diff; fix what they find
   before the PR opens.
2. **Create PR** — push branch, open PR via `mcp__github__create_pull_request`.
3. **Answer every finding.** Qodo findings through the Qodo MCP tools
   (`pr-review-mark-implemented` or `pr-review-dismiss`, with the reason);
   every other finding by a commit or a reasoned reply. There is no such thing as "pre-existing" or
   "unrelated to this change" — if you can see it, you own it. If a checksum is
   wrong, the user gets a broken install; fix it.
4. **Merge** via `mcp__github__merge_pull_request` (not `gh pr merge`) when
   `merge_gate` in punt-kit/standards/pr-review.md holds.

## Standards References

- [Distribution](https://github.com/punt-labs/punt-kit/blob/main/standards/distribution.md)
- [Release Process](https://github.com/punt-labs/punt-kit/blob/main/standards/release-process.md)
- [GitHub](https://github.com/punt-labs/punt-kit/blob/main/standards/github.md)
