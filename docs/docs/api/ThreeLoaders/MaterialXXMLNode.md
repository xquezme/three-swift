---
title: "MaterialXXMLNode"
sidebar_label: "MaterialXXMLNode"
description: "XML element node consumed by the MaterialX parser helpers."
---

```swift title="Declaration"
public final class MaterialXXMLNode
```

XML element node consumed by the MaterialX parser helpers.

## Initializers

### init

```swift title="Declaration"
public init(element: String, attributes: [String: String] = [:], nodePath: String = "")
```

## Properties

### element

```swift title="Declaration"
public let element: String
```

The XML element name.

### attributes

```swift title="Declaration"
public let attributes: [String: String]
```

The XML attributes.

### children

```swift title="Declaration"
public var children: [MaterialXXMLNode] = []
```

Child nodes in document order.

### nodePath

```swift title="Declaration"
public var nodePath: String
```

Mesh/document path assigned by the document parser.

## Methods

### getAttribute

```swift title="Declaration"
public func getAttribute(_ name: String) -> String?
```

Returns an attribute value by name.

### add

```swift title="Declaration"
public func add(_ child: MaterialXXMLNode)
```

Appends a child node.

### strictInterfaceValidator

```swift title="Declaration"
public static func strictInterfaceValidator() -> (MaterialXXMLNode, MaterialXLog) -> Void
```

Creates a validator that checks MaterialX node inputs against resolved node definitions.

The returned closure walks the XML node tree, reports unknown inputs and input type
mismatches to the supplied `MaterialXLog`, and recurses through `materialx`,
`nodegraph`, and nested node elements.

```js
const validate = createStrictInterfaceValidator();
validate( rootNode, log );
```

```swift
let validate = MaterialXXMLNode.strictInterfaceValidator()
validate(rootNode, log)
```

### parseMaterialXNodeTree

```swift title="Declaration"
public func parseMaterialXNodeTree(
    createNode: (MaterialXXMLNode, String) -> MaterialXXMLNode,
    addNode: (MaterialXXMLNode) -> Void,
    nodePath: String = "",
) -> MaterialXXMLNode
```

Parses an XML node and its descendants using MaterialX node callbacks.

```js
const node = parseMaterialXNodeTree( rootXML, createNode, addNode );
```

```swift
let node = (root).parseMaterialXNodeTree() { xml, path in MaterialXXMLNode(element: xml.element, nodePath: path) } addNode: { _ in }
```

Defined in `Packages/ThreeAuthoring/Sources/ThreeLoaders/MaterialX/MaterialXParser.swift` and module `ThreeLoaders`.

