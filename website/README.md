# ThreeSwift documentation site

The public documentation at <https://xquezme.github.io/three-swift-metal/> is a statically generated Docusaurus site deployed to GitHub Pages. It uses no hosted search service and no external API at runtime. ThreeSwift supports iOS and macOS as first-class platforms, with tvOS and visionOS also declared by the package. Node and Docusaurus are development-only tools in this directory; no docs dependency enters the Swift package products.

## Structure

- `docs/` — current documentation published as **Next** at `/docs/next/`:
  - `docs/index.md` — documentation overview.
  - `docs/guides/` — Getting Started, Migration Guide, and Architecture.
  - `docs/modules/` — module overview pages.
  - `docs/coverage/` — three.js r187 documentation page and upstream test migration coverage manifests.
  - `docs/api/<Module>/<Type>.md` — generated API reference pages. Do not edit these by hand.
- `versioned_docs/version-0.1.0/` — frozen snapshot of the baseline release published at `/docs/`.
- `versioned_sidebars/` and `versions.json` — released version sidebars and the published version list.
- `sidebars.ts` / `api-sidebar.json` — documentation sidebar; the API part is refreshed with the API pages.
- `docusaurus.config.ts` — site metadata, JSON-LD, navbar/footer, version configuration, paired-tabs scripts and styles.
- `src/css/custom.css`, `src/pages/index.tsx`, `src/pages/index.module.css` — Apple-style theme and landing page.
- `static/img/` — logo and favicon; `static/js/paired-tabs.js` and `static/css/paired-tabs.css` — progressive-enhancement language switch.
- `static/robots.txt` — crawler policy pointing at the sitemap.
- `scripts/generate-api-docs.mjs` — deterministic API reference generator (Node standard library only).
- `scripts/postbuild.mjs` — writes `llms.txt`, `llms-full.txt`, and per-page Markdown mirrors, and verifies robots/sitemap output.

## Local development

Requirements: Node 22 or newer and npm.

```bash
make docs-install                   # npm --prefix website ci
make docs-api                       # regenerate generated API pages
make docs-api-check                 # verify API pages are current
make docs-build                     # static build into website/build
make docs-dev                       # local Docusaurus development server (npm start)
make docs-serve                     # serve website/build locally
make docs-version VERSION=X.Y.Z     # snapshot versioned docs
```

The underlying npm commands remain available:

`npm --prefix website run build` regenerates the API reference first, runs the Docusaurus production build with broken links and anchors treated as errors, and runs `scripts/postbuild.mjs`. From the repository root, `Scripts/build-docs.sh` runs `npm ci` and the full build for CI parity.

## API reference generation

`scripts/generate-api-docs.mjs` scans public `class`, `struct`, `enum`, `actor`, `protocol`, and `typealias` declarations across `Sources/**/*.swift`, including public members, initializers, enum cases, nested types, and extension members, along with their `///` documentation comments and paired examples. It writes `docs/api/<Module>/<Type>.md`, one index per module, `docs/api/index.md`, and `sidebars.ts`-consumable `api-sidebar.json`.

```bash
npm --prefix website run docs:api         # regenerate and write the pages
npm --prefix website run docs:api:check   # verify the committed pages are current
```

Always regenerate after changing public Swift declarations or documentation comments and commit the regenerated files. The `docs` GitHub Actions workflow runs `docs:api:check` before building. Generated declaration blocks use a titled `swift` fence (`swift title="Declaration"`) so `Scripts/check-docs.swift` treats only real `js`/`swift` example pairs as examples. MDX-sensitive characters in prose are escaped outside code fences.

## Authoring rules

- Every code example is a pair of adjacent fenced blocks: `js` first, `swift` second. `static/js/paired-tabs.js` finds adjacent Docusaurus code blocks, adds a segmented Three.js / Three.swift switch, persists the choice in `localStorage`, and syncs all pairs on the page. Both code blocks remain in the static HTML. Non-example fences such as `bash` or `text` are not paired.
- Public symbols keep documentation comments with paired examples where three.js has an example.
- Run `swift Scripts/check-docs.swift` after editing Markdown or documentation comments. It scans Swift documentation comments plus `website/docs/` and `website/versioned_docs/`.
- `llms.txt`, `llms-full.txt`, and `.md` mirrors next to HTML routes are build output only; do not commit files under `build/`.

## Versioned docs release workflow

Released documentation is immutable. The baseline `0.1.0` snapshot is stored in `versioned_docs/version-0.1.0/` and served at `/docs/`; the current `docs/` tree is served as Next at `/docs/next/`.

To publish documentation for a new release:

1. Update the current docs under `website/docs/` and regenerate the API reference with `npm --prefix website run docs:api`; run `npm --prefix website run build` and `swift Scripts/check-docs.swift`.
2. Run `make release-prepare VERSION=X.Y.Z` to update `CHANGELOG.md`, regenerate API docs, create the versioned docs snapshot, and update `website/docusaurus.config.ts`. The script performs the equivalent of:

   ```bash
   npm --prefix website run docs:version X.Y.Z
   ```

   This copies `website/docs/` into `website/versioned_docs/version-X.Y.Z/`, writes `website/versioned_sidebars/version-X.Y.Z-sidebars.json`, and updates `website/versions.json`.
3. Rebuild with `npm --prefix website run build` and verify `/docs/...` serves the new release, `/docs/next/...` serves current docs, and the version dropdown lists both.
4. Commit the updated `website/docs/`, regenerated `website/docs/api/`, `website/versioned_docs/version-X.Y.Z/`, `website/versioned_sidebars/version-X.Y.Z-sidebars.json`, and `website/versions.json` together.

Never edit files inside a released `website/versioned_docs/version-*` directory by hand. Fix content in `website/docs/` and include the fix in the next snapshot, or restore from the release tag when a release-only correction is required.

## GitHub Pages deployment

The documentation site is deployed to GitHub Pages by `.github/workflows/docs.yml` on every push to `main` and by manual workflow dispatch. GitHub Pages must be configured with **Source: GitHub Actions**; the site is served from `https://xquezme.github.io/three-swift-metal/` with `baseUrl: '/three-swift-metal/'` from `docusaurus.config.ts`. The workflow installs docs dependencies, verifies the generated API reference, builds the static site into `website/build`, uploads the Pages artifact, and deploys it with `actions/deploy-pages`.

## Static outputs and metadata

- `sitemap.xml` — produced by the classic preset sitemap plugin with `changefreq: weekly` and `priority: 0.5`.
- `robots.txt` — copied from `static/robots.txt` and points to `https://xquezme.github.io/three-swift-metal/sitemap.xml`.
- JSON-LD — `headTags` in `docusaurus.config.ts` emits `WebSite`, `SoftwareSourceCode`, and `Organization` structured data on every page; Docusaurus supplies canonical and Open Graph tags.
- `build/llms.txt` — Markdown index of every guide, module, and API page for each documentation version, with titles, URLs, Markdown mirror links, and descriptions.
- `build/llms-full.txt` — concatenated Markdown of every documentation page, including the versioned snapshot.
- `build/**/*.md` — source Markdown mirrors written next to each HTML route (for example `build/docs/guides/getting-started.md` and `build/docs/next/guides/getting-started.md`).
- `build/js/paired-tabs.js` and `build/css/paired-tabs.css` — paired-example runtime and styles, loaded from the base URL.
