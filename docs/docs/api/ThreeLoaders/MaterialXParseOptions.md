---
title: "MaterialXParseOptions"
sidebar_label: "MaterialXParseOptions"
description: "Options used while parsing a MaterialX document."
---

```swift title="Declaration"
public struct MaterialXParseOptions
```

Options used while parsing a MaterialX document.

## Properties

### interfaceValidator

```swift title="Declaration"
public var interfaceValidator: ((MaterialXXMLNode, MaterialXLog) -> Void)?
```

Validates node interfaces before translation.

### nodeResolver

```swift title="Declaration"
public var nodeResolver: ((MaterialXNode, String?) -> Node?)?
```

Builds TSL nodes for MaterialX nodes before the built-in library.

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

