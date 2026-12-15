# Contributing to Three.swift

ThreeSwift is a port of three.js r187 to Swift and Metal, with first-class iOS and macOS support across Apple platforms. This file explains how to set up and submit work.

## Setup

```bash
git clone https://github.com/xquezme/three-swift-metal.git
cd three-swift-metal
make build
make test
make check
make help
```

Requirements: macOS 15+ or iOS 18+, Swift 6.2+, Xcode 26+ (CI uses Xcode 27.1), a Metal-capable Mac for snapshot tests, and an iOS Simulator runtime for simulator test runs. The package products have no dependency toolchain. The documentation site under `website/` is development-only and needs Node 22+ and npm when you build or maintain docs.

ThreeSwift supports iOS and macOS as first-class platforms. Build and run the iOS checks alongside the macOS checks when you change shared code:

```bash
make apple-platforms
make ios-test IOS_SIM_TEST_DESTINATION='platform=iOS Simulator,name=iPhone 17'
```

`make apple-platforms` runs the iOS device build, iOS Simulator build, and Simulator `build-for-testing` gate. When a Simulator runtime is installed, run the iOS suite with `make ios-test` (override `IOS_SIM_TEST_DESTINATION` with another destination). `make lint` runs the fast static checks, and `make check` runs the complete `Scripts/check.sh` suite. Modular targets live under `Makefile.d/` (`build.mk`, `test.mk`, `quality.mk`, `platform.mk`, `docs.mk`, `common.mk`, `help.mk`).
tvOS 18+ and visionOS 2+ targets are declared in `Package.swift` and can be checked with `make tvos-build` and `make visionos-build`; keep any platform guards compatible with them.

## How work is organized

- One PR ports one upstream three.js r187 class or one tightly related add-on slice.
- Use the Port Loop: write the failing Swift Testing test, port the minimal API and behavior from the upstream source, make it pass, add docs, run `make check`, commit.
- Match upstream names, defaults, property mutability, and method base names. Do not invent behavior.
- If something cannot be ported directly, record the reason and the Apple-native replacement in internal contributor notes (outside the public tree) and mention it in the PR.
- Update `skills/threejs-to-three-swift/references/api-mapping.md` in the same PR that adds or changes translation-surface API.
- Update `CHANGELOG.md` with what the change adds, changes, fixes, or removes in final user-facing terms. Never mention prompts, requests, plans, intermediate stages, or unfinished work; keep bullets concise and update them in place.

## Commits and pull requests

- Commits use Conventional Commits, imperative mood, lowercase scope where helpful:
  `feat(math): port Vector3`, `fix(renderer): restore depth clear`, `docs(math): add Vector3 examples`.
- Keep commits buildable and tested.
- History stays linear: rebase on the latest `main`, never merge. PRs are squash-merged into one commit. Fill in the PR template checklist.
- Use platform-neutral Foundation, CoreGraphics, CoreVideo, ImageIO, and Metal APIs first. Put platform-only code behind `#if os(iOS)` or `#if os(macOS)` inside the file that needs it, with equivalent behavior on both platforms and no AppKit-only types in public API.
- Never submit anything you have not built and tested locally. macOS `swift build -Xswiftc -warnings-as-errors`, `swift test`, `Scripts/check.sh`, and the iOS device and Simulator builds must pass for shared code changes; run the iOS Simulator suite when a runtime is available.
- Do not mention tools, assistants, or automation in commits, PRs, issues, or release notes. Write in the maintainer's voice. No emoji. No co-author trailers for tools.
- Never commit temporary files, helper scripts, generated manifests, or local research checkouts. The public tree contains only shippable code, tests, docs, and standard project files.

## Tests

- Swift Testing only (`import Testing`). Port the corresponding upstream test cases first; then add Swift-specific tests.
- Snapshot tests use the in-house `ThreeSnapshotTesting` product. Record with `make snapshot-record FILTER=<Suite>` (equivalent to `THREE_SWIFT_SNAPSHOT_RECORD=1 swift test --filter <Suite>`), inspect the changed PNGs, and commit them. Run `make snapshot-verify` to confirm goldens without recording. CI never records snapshots; it fails if record mode is enabled under `CI`.

## Docs

- Documentation comments on every public symbol. If the upstream docs page has a code example, include a paired example: a `js` fence immediately followed by a `swift` fence.
- The static Docusaurus site lives under `website/`. The landing page and guides are in `website/docs/index.md` and `website/docs/guides/`, module overviews in `website/docs/modules/`, and the versioned release snapshot in `website/versioned_docs/`. The full workflow is in [website/README.md](website/README.md).
- API reference pages under `website/docs/api/` are generated from public Swift declarations and their documentation comments. Regenerate with `npm --prefix website run docs:api` after changing public API; never edit generated API pages by hand.
- Run `swift Scripts/check-docs.swift`, `npm --prefix website run docs:api:check`, and `Scripts/build-docs.sh` (or `npm --prefix website run build`) when docs change.
- Authoring rule: every code example is a pair of adjacent `js` (first) and `swift` (second) fences. The paired-tabs script presents them as a Three.js / Three.swift switch. Non-example fences such as `bash` and `text` are not paired.

### Versioning docs

- Released docs snapshots are immutable; never hand-edit files under `website/versioned_docs/version-*` or `website/versioned_sidebars/` for a past release.
- For a release, update `website/docs/`, run `npm --prefix website run docs:api`, then create the snapshot with `npm --prefix website run docs:version X.Y.Z`.
- Update `docs.lastVersion` and the `versions` map in `website/docusaurus.config.ts`, rebuild, and commit `website/docs/`, `website/versioned_docs/version-X.Y.Z/`, `website/versioned_sidebars/version-X.Y.Z-sidebars.json`, and `website/versions.json` together.

## Releasing

Releases are maintained by `@xquezme`; publishing is restricted to that GitHub account in both `Scripts/release.sh` and the tag-triggered `.github/workflows/release.yml` workflow.

- SemVer `0.x.y` with annotated tag `v0.x.y`; release notes are extracted from `CHANGELOG.md`.
- Prepare the release with `make release-prepare VERSION=X.Y.Z` (updates `CHANGELOG.md`, regenerates API docs, snapshots versioned docs, and updates `website/docusaurus.config.ts`), review and commit the generated changes.
- Verify with `make release-verify VERSION=X.Y.Z`, then create the tag with `make release-tag VERSION=X.Y.Z`.
- Publish with `make release-publish VERSION=X.Y.Z`; this pushes `main` and the tag, and the release workflow runs the checks and creates the GitHub Release with notes from `CHANGELOG.md`.
- Documentation deploys to GitHub Pages from `main` through `.github/workflows/docs.yml`; the repository Pages source must stay set to GitHub Actions.
