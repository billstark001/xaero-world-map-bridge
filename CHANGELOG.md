# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.1] - 2026-12-11

### Added

- A Fabric target for Minecraft 26.4 with Xaero's World Map 1.47.4, including CI builds and local client checks.

### Changed

- Collect Modrinth bundles from the configured targets and current mod version, excluding stale build artifacts.
- Select loaders per Minecraft target. NeoForge 26.4 distribution is deferred pending Xaero's adaptation to the NeoForge `GuiLayer` API removal and the upstream ASM frame-computation fix; the release contains nine artifacts.

### Fixed

- Adapted all map rendering Mixin callbacks to the single-argument `extractRenderState` method used by Xaero on Minecraft 26.4.
- Updated Fabric Loom to 1.19.7 and Gradle to 9.8.0 so Minecraft 26.4's Mojang LWJGL builds can be resolved; Gradle now runs on Java 25.
- Updated the development Fabric Loader to 0.20.1 to satisfy Fabric API's Minecraft 26.4 dependency requirements.
- Updated ModDevGradle to 2.0.150 for Minecraft 26.4's NeoForge development dependencies.
- Backported Fabric API's integrated-server shutdown fix to the 1.21.11, 26.1.2, and 26.2 test environments, updated the 26.3 test dependency to include the upstream fix, and bounded each graphical test's execution time.
- Used Minecraft key constants in client tests so map opening and closing work with both GLFW key codes and SDL scancodes.
- Separated NeoForge smoke-test build preparation from client startup deadlines and reused an isolated Gradle cache across targets.
- Extended Xaero bytecode verification to validate render method parameter descriptors as well as exact map-layer anchors.

## [0.2.0] - 2026-10-18

### Added

- A minimal map-and-bridge mod icon shared by the Fabric and NeoForge distributions.

### Changed

- Extended the verified Xaero World Map compatibility matrix through 1.47 and updated all eight build targets to the published 1.47.0 artifacts.
- Generated isolated Fabric and NeoForge build projects from shared target metadata, removing per-version build scripts.
- Consolidated version-specific Minecraft adapters and Mixin sources using the Manifold preprocessor, with shared loader metadata and unchanged eight-target build outputs.

## [0.1.2] - 2026-09-19

### Added

- Fabric and NeoForge toolchain targets for Minecraft 26.3 with Xaero's World Map 1.46.
- Guidance for using Xaero's public map-element graphics (including text and textures) and vanilla widgets directly, without introducing a competing bridge API.

### Changed

- Extended the bytecode-verified Xaero compatibility baseline through the 1.46 release line while retaining open upper-bound dependency predicates.

## [0.1.1] - 2026-08-25

### Added

- MIT license, a Modrinth-ready project description, and a one-command script that builds every target and collects the six distributable JARs in `build/modrinth`.
- A validated, retryable release workflow that publishes the six loader-specific artifacts to GitHub Releases and, when configured, Modrinth.

### Changed

- Updated the build and bytecode-verification baseline to Xaero's World Map 1.45.0.
- Allowed later Minecraft patch releases within each artifact's tested release line while keeping earlier, untested versions and binary-incompatible lines excluded.
- Changed Xaero, NeoForge, and Fabric Loader metadata to minimum-only requirements, consistent with the existing Java predicate, so later dependency releases can load on a best-effort basis.
- Made all Xaero Mixin entry points fail soft outside the verified range instead of aborting startup when an upstream method or anchor changes.
- Removed the redundant direct Fabric API requirement from bridge metadata; Xaero's Fabric artifact continues to declare Fabric API itself.

### Fixed

- Corrected the documented Minecraft, loader, and Xaero compatibility guarantees and release instructions.
- Updated the NeoForge smoke test to read the shared development run directory used by every target.

## [0.1.0] - 2026-07-29

### Added

- A loader-neutral client API for registering ordered map and UI overlays on Xaero's World Map.
- Map overlay contexts with camera coordinates, map scale, screen dimensions, world-to-screen conversion, and canonical `namespace:path` dimension keys.
- UI overlay contexts for drawing above Xaero's interface.
- Closeable overlay registrations with deterministic ordering, replacement by identifier, explicit unregistration, and per-renderer failure isolation.
- An exact map-layer injection immediately before Xaero renders map elements, plus an opt-in tail fallback for compatibility diagnostics.
- Fabric and NeoForge artifacts for Minecraft 1.21.11, 26.1.2, and 26.2, covering the documented Xaero World Map 1.40--1.44 compatibility matrix.
- Optional Fabric Mod Menu configuration for enabling map overlays, UI overlays, and the tail fallback.
- Persistent settings with atomic loading, strict validation, predictable defaults, and support for parentless configuration paths.
- One-time diagnostics for missing exact hooks and renderer failures.
- Loader-neutral JUnit tests for contexts, registrations, renderer isolation, settings persistence, and distribution metadata.
- Local Fabric Client GameTests that open Xaero's map and verify callback contexts, registration lifecycle, enable and disable behavior, and rendered screenshot pixels on every supported Minecraft target.
- Local NeoForge client startup smoke tests for every supported Minecraft target.
- Automated builds for the complete Fabric and NeoForge target matrix.
- Automated bytecode verification of the exact injection anchor across every published Xaero artifact in the supported release matrix.
- Contributor documentation for testing, Conventional Commits, and Keep a Changelog.

[Unreleased]: https://github.com/billstark001/xaero-world-map-bridge/compare/v0.2.1...HEAD
[0.2.1]: https://github.com/billstark001/xaero-world-map-bridge/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/billstark001/xaero-world-map-bridge/compare/v0.1.2...v0.2.0
[0.1.2]: https://github.com/billstark001/xaero-world-map-bridge/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/billstark001/xaero-world-map-bridge/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/billstark001/xaero-world-map-bridge/releases/tag/v0.1.0
