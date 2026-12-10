# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.9.5] - 2026-12-10

### Added

- Add `.gitattributes` to normalize line endings to Unix `LF`.
- Add `version_lt` numeric SemVer comparison for self-updates, supporting multi-digit version segments.
- Add ShellCheck lint gate to CI and release verification plus `SHA256SUMS` asset generation to the release workflow.
- Document `mktemp`, `readlink`, `find`, and `xargs` in `README.md` prerequisites.

### Changed

- Isolate global Git configuration during Bats test execution (`#47`).
- Align `README.md`, `DEVELOPMENT.md`, and `test/conf/README.md` with current CLI behavior and documentation standards.
- Replace stale `options.clone` keys with `cloneOptions` in `src/projects.json` and listing test fixtures.
- Upgrade GitHub Actions workflows to Node.js 24-compatible action versions (`actions/checkout@v7`, `softprops/action-gh-release@v3`).

### Fixed

- Handle read-only working directories cleanly across `list`, `install`, `update`, and self-update, and report `curl` write failures cleanly (`#49`).
- Fix typos, default stream name (`main`), and `--clone-options <options>` placeholder in `help` output.
- Resolve ShellCheck warnings and info diagnostics across `src/installer.sh` and Bats tests.

### Removed

- Remove workspace-local `git-brx` skill (provided by the installed `git-brx` plugin).

## [2.9.4] - 2026-11-05

### Added

- Replace sunsetted `drs` support with `git-drev` integration and `--skip-git-drev` option (`#45`).
- Add `git-brx` workflow rules and skill configuration (`#44`).

## [2.9.3] - 2026-07-14

### Fixed

- Strip trailing carriage return characters from `jq` outputs (`#41`).

## [2.9.2] - 2026-07-14

### Fixed

- Restrict submodule updates to projects with `update` enabled (`#39`).

## [2.9.1] - 2026-07-14

### Added

- Add recursive Git submodule initialization and update support (`#37`).

## [2.9.0] - 2026-07-13

### Changed

- Rename project and release artifacts to `repo-installer`.
- Update `bats`, `bats-assert`, and `bats-support` submodules.

[Unreleased]: https://github.com/bvarnai/repo-installer/compare/v2.9.5...HEAD
[2.9.5]: https://github.com/bvarnai/repo-installer/compare/v2.9.4...v2.9.5
[2.9.4]: https://github.com/bvarnai/repo-installer/compare/v2.9.3...v2.9.4
[2.9.3]: https://github.com/bvarnai/repo-installer/compare/v2.9.2...v2.9.3
[2.9.2]: https://github.com/bvarnai/repo-installer/compare/v2.9.1...v2.9.2
[2.9.1]: https://github.com/bvarnai/repo-installer/compare/v2.9.0...v2.9.1
[2.9.0]: https://github.com/bvarnai/repo-installer/releases/tag/v2.9.0
