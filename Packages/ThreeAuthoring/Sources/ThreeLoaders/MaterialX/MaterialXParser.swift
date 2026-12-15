import Foundation

/// XML element node consumed by the MaterialX parser helpers.
public final class MaterialXXMLNode {
    /// The XML element name.
    public let element: String
    /// The XML attributes.
    public let attributes: [String: String]
    /// Child nodes in document order.
    public var children: [MaterialXXMLNode] = []
    /// Mesh/document path assigned by the document parser.
    public var nodePath: String

    public init(element: String, attributes: [String: String] = [:], nodePath: String = "") {
        self.element = element
        self.attributes = attributes
        self.nodePath = nodePath
    }

    /// Returns an attribute value by name.
    public func getAttribute(_ name: String) -> String? {
        attributes[name]
    }

    /// Appends a child node.
    public func add(_ child: MaterialXXMLNode) {
        children.append(child)
    }
}
private final class MaterialXXMLTreeBuilder: NSObject, XMLParserDelegate {
    var root: MaterialXXMLNode?
    private var stack: [MaterialXXMLNode] = []

    nonisolated func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:],
    ) {
        let node = MaterialXXMLNode(element: elementName, attributes: attributeDict)
        if let parent = stack.last {
            parent.add(node)
        } else {
            root = node
        }
        stack.append(node)
    }

    nonisolated func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
    ) {
        _ = stack.popLast()
    }
}
extension MaterialXXMLNode {
    /// Parses an XML node and its descendants using MaterialX node callbacks.
    ///
    /// ```js
    /// const node = parseMaterialXNodeTree( rootXML, createNode, addNode );
    /// ```
    ///
    /// ```swift
    /// let node = (root).parseMaterialXNodeTree() { xml, path in MaterialXXMLNode(element: xml.element, nodePath: path) } addNode: { _ in }
    /// ```
    public func parseMaterialXNodeTree(
        createNode: (MaterialXXMLNode, String) -> MaterialXXMLNode,
        addNode: (MaterialXXMLNode) -> Void,
        nodePath: String = "",
    ) -> MaterialXXMLNode {
        let materialXNode = createNode(self, nodePath)
        if !materialXNode.nodePath.isEmpty {
            addNode(materialXNode)
        }
        for childNodeXML in self.children {
            let childMXNode = (childNodeXML).parseMaterialXNodeTree(
                createNode: createNode,
                addNode: addNode,
                nodePath: materialXNode.nodePath,
            )
            materialXNode.add(childMXNode)
        }
        return materialXNode
    }
}
extension String {
    /// Parses XML text into a MaterialX node tree.
    ///
    /// ```js
    /// const root = parseMaterialXText( text, createNode, addNode );
    /// ```
    ///
    /// ```swift
    /// let root = try (text).parseMaterialXText() { xml, path in MaterialXXMLNode(element: xml.element, nodePath: path) } addNode: { _ in }
    /// ```
    public func parseMaterialXText(
        createNode: (MaterialXXMLNode, String) -> MaterialXXMLNode,
        addNode: (MaterialXXMLNode) -> Void,
    ) throws -> MaterialXXMLNode {
        guard let data = self.data(using: .utf8) else {
            throw MaterialXParseError.invalidUTF8
        }
        let parser = XMLParser(data: data)
        let builder = MaterialXXMLTreeBuilder()
        parser.delegate = builder
        guard parser.parse(), let root = builder.root else {
            throw MaterialXParseError.invalidXML(parser.parserError?.localizedDescription ?? "Invalid MaterialX XML")
        }
        return (root).parseMaterialXNodeTree(createNode: createNode, addNode: addNode)
    }
}

/// Errors reported by the MaterialX XML parser helpers.
public enum MaterialXParseError: Error, Sendable, Equatable {
    case invalidUTF8
    case invalidXML(String)
}
