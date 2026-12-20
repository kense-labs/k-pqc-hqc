# Changelog

All notable changes to `k-pqc-hqc` follow [SemVer 2.0.0](https://semver.org/) and the K ecosystem versioning policy.

## [0.1.2] - 2026-12-20

### Changed
- Achieved **100.00% E2E `.k` source-line coverage** (103/103 executable lines via `clang --coverage` + `llvm-cov`).
- Added complete bilingual documentation (`README.md` in English + `README.zh-CN.md` in Simplified Chinese) under the MIT License.
- Re-verified `k task ci`, dual-bound TLC 1.7.4 formal proofs, source mutation counterexample, and consumer SemVer installation on K `>=0.8.5`.

## [0.1.1] - 2026-12-20

### Fixed
- Scoped internal module namespace to `pqc_hqc_core` (`internal/pqc_hqc_core.k`) to guarantee collision-free multi-package imports across the 2,020-library K ecosystem.
- Re-verified `k task ci`, dual-bound TLC 1.7.4, source mutation witness, and consumer SemVer `^0.1.0` resolution.

## [0.1.0] - 2026-12-20

### Added
- Pure-K implementation of `pqc_hqc` (纠错码密钥封装) on K `>=0.8.5`.
- Clean modular layout (`pqc_hqc.k` facade + `internal/` core).
- End-to-end test (`tests/e2e.k`), finite-domain oracle (`verification/model.k`), dual-bound TLC 1.7.4 verification, and mutation counterexample.
- Declarative `k.kcl` + `k.lock` package manifest with `tasks` and SemVer tag `v0.1.0`.
