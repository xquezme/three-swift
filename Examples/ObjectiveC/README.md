# Objective-C Example

A macOS Objective-C example for the `ThreeSwift` product. `ThreeSwift` provides Objective-C wrappers for math values, scene objects, cameras, lights, geometries, materials, textures, loaders, exporters, controls, animation, audio, helpers, postprocessing, and Metal rendering when you enable the `ObjC` SwiftPM trait.

## Build and run

Run these commands from the repository root:

```bash
make example-objc-build
make example-objc-run
```

Render one PNG and exit:

```bash
make example-objc-render
# or
swift run --package-path Examples/ObjectiveC ObjCShowcase --render /tmp/objc-showcase.png
```

The example is a standalone SwiftPM package. Its `ObjCShowcase` target uses Objective-C and imports the generated `ThreeSwift` module with the `ObjC` trait enabled.
