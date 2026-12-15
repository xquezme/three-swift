# Third-party notices

ThreeSwift is a Swift port of Three.js. This file records the projects and
licenses that the repository adapts or follows.

## Three.js

- Project: Three.js — https://github.com/mrdoob/three.js
- Revision: ``
- License: MIT — Copyright © 2010-2026 Three.js authors
- Use: behavioral reference for the port, adapted documentation, and test
  fixtures copied with attribution.

### Test fixtures

Binary and text fixtures adapted from Three.js `test/` and `examples/` remain under the
Three.js MIT license. Each fixture directory that contains copied material includes a
`SOURCE.md` file naming the original paths.

## Codec algorithm references (added when the codecs land)

The pure-Swift codecs in `ThreeCodecs` are independent Swift implementations whose
behavior and test vectors follow these projects:

- Draco — Apache License 2.0 — https://github.com/google/draco
- Basis Universal — Apache License 2.0 — https://github.com/BinomialLLC/basis_universal
- meshoptimizer — MIT — https://github.com/zeux/meshoptimizer
- zstd — BSD-3-Clause / MIT dual license — https://github.com/facebook/zstd
- fflate — MIT — https://github.com/101arrowz/fflate
- KTX-Software / ktx-parse — Apache License 2.0 / MIT
- mikktspace — zlib license — https://github.com/mmikk/MikkTSpace

Full license texts and attribution for each ported codec are added with the codec's
directory under `Sources/ThreeCodecs/` and linked from this file.
