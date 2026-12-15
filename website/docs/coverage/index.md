---
title: Coverage
sidebar_label: Coverage
description: Three.js r187 documentation page and upstream test migration coverage for ThreeSwift.
sidebar_position: 1
---

These public coverage documents track how ThreeSwift maps the three.js r187 documentation pages and upstream test suite. They complement the migration skill: the skill explains how to translate an API or scene, while these manifests record the complete upstream inventory, what is ported, and where gaps remain.

## Files

- [`docs-pages.md`](docs-pages.md) — one row for every three.js r187 `docs/pages/*.html.md` entry, with kind, status, mapped Swift module, primary type, and notes.
- [`upstream-tests.md`](upstream-tests.md) — one row for every three.js r187 `test/unit/**/*.tests.js` file, with area, matching Swift Testing file(s), migration status, and notes.

## Snapshot

Counts for the current r187 snapshot:

- Documentation pages: **836** rows (all `docs/pages/*.html.md` entries; the rendered `.html` mirrors are duplicates and are not counted).
  - `ported`: 334
  - `partial`: 19
  - `planned`: 434
  - `not applicable`: 49
- Upstream test files: **269** rows (all `test/unit/**/*.tests.js` files: 244 under `src`, 24 under `addons`, 1 under `tsl`).
  - `migrated`: 200
  - `partially migrated`: 5
  - `native-only equivalent`: 5
  - `planned`: 59

Status definitions are repeated in each manifest. `partial` means a class or feature exists but a material part of the upstream API or renderer behavior is deferred; `planned` means it is not ported yet, with an intended destination module/type where one is known; `not applicable` covers browser, DOM, WebXR, WebGPU-internal, or third-party-dependent surface that does not fit the Metal-only port.

## Methodology

### Docs pages

Every upstream documentation page is classified by its upstream source location and matched by three.js class or module name against public Swift types in `Sources/**` and the rows in `skills/threejs-to-three-swift/references/api-mapping.md`. Names are matched after stripping `THREE.`/`HTML` page prefixes. Core classes map to the owning Swift module and type; node/TSL pages and unported add-ons name the intended module/type where known. Add-on pages are classified from their upstream source tree (`examples/jsm`), module pages from `module-*` names, and renderer internals from the common/WebGPU renderer tree.

Notes document the Apple-platform equivalents for browser-only APIs.

### Upstream tests

Upstream test files are matched to Swift Testing files by class/module name: `Class.tests.js` maps to `Tests/<Module>Tests/ClassTests.swift`. Overrides record cases where a Swift suite lives under another name (for example the combined `RenderTargetTests.swift` for `RenderTarget3D`, or `InterpolantTests.swift` for custom interpolants) and native-only equivalents where the Metal implementation replaces the upstream internals (built-in MSL shaders, typed uniform mirrors, and renderer sorting). Upstream test files with no Swift counterpart are marked `planned`; partial suites list the missing slice in notes.

Native-only suites with no single upstream test file in r187 include `ThreeControlsTests`, `ThreeRenderMetalTests`, `ThreePostprocessingTests`, `ThreeDSLTests`, `ThreeCodecsTests`, `ThreeShaderTranspilerTests`, `ThreeSnapshotTestingTests`, `ThreeSwiftTests`, `ThreeMacrosTests`, `ThreeExportersTests`, and additional files in the math, core, geometry, object, texture, and curve test modules.

## Regenerating and updating

The mapping decisions and notes are curated in the two manifests. The checked-in generator validates the inventories, preserves curated rows, adds new upstream entries as `planned`, drops rows that no longer exist in the checkout, and refreshes summary counts deterministically:

```bash
swift Scripts/generate-coverage.swift --upstream <path-to-three.js-r187-checkout>
```

It writes `Docs/coverage/docs-pages.md` and `Docs/coverage/upstream-tests.md` in place (use `--output <directory>` to write elsewhere). The script reads the upstream page and test filenames and each docs page's source-link category; it does not embed local checkout paths or copy upstream source files or scripts into the repository.

To update coverage after porting a class or migrating tests:

1. Run the generator against a three.js r187 checkout.
2. Edit the affected row(s) in `docs-pages.md` and/or `upstream-tests.md`: status, mapped module/type, Swift test files, and notes.
3. Run `swift Scripts/check.sh` to verify the package, tests, documentation fences, public text, and skill coverage.
4. Update the snapshot counts in this README when the totals change.

## Documentation site

Both manifests are plain Markdown with standard tables and relative links. The Docusaurus site mirrors them under `website/docs/coverage/` as the Coverage section so the published documentation exposes the docs-page mapping and test-migration coverage alongside the guides and API reference.