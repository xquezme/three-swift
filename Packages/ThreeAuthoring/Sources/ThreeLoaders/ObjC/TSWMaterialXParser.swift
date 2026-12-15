#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWMaterialXXMLNode)
    public final class TSWMaterialXXMLNode: NSObject {
        let value: MaterialXXMLNode
        public init(value: MaterialXXMLNode) {
            self.value = value
            super.init()
        }
        @objc(initWithElement:attributes:nodePath:) public init(
            element: String,
            attributes: [String: String],
            nodePath: String,
        ) {
            value = MaterialXXMLNode(element: element, attributes: attributes, nodePath: nodePath)
            super.init()
        }
        @objc public var element: String { value.element }
        @objc public var nodePath: String { value.nodePath }
        @objc public var attributes: [String: String] { value.attributes }
        @objc public var children: [TSWMaterialXXMLNode] { value.children.map(TSWMaterialXXMLNode.init(value:)) }
        @objc(getAttributeWithName:) public func getAttribute(_ name: String) -> String? { value.getAttribute(name) }
        @objc(addChild:) public func add(_ child: TSWMaterialXXMLNode) { value.add(child.value) }
    }

    @objc(TSWMaterialXParser)
    public final class TSWMaterialXParser: NSObject {
        @objc(parseMaterialXText:error:) public static func parseText(_ text: String) throws -> TSWMaterialXXMLNode {
            let root = try (text).parseMaterialXText { node, path in
                MaterialXXMLNode(element: node.element, attributes: node.attributes, nodePath: path)
            } addNode: { _ in
            }
            return TSWMaterialXXMLNode(value: root)
        }
        @objc(validateInterfacesWithRoot:log:) public static func validateInterfaces(
            _ root: TSWMaterialXXMLNode,
            log: TSWMaterialXLog,
        ) {
            let validate = MaterialXXMLNode.strictInterfaceValidator()
            validate(root.value, log.value)
        }
        @objc(parseMaterialXNodeTreeWithRoot:createNode:addNode:) public static func parseNodeTree(
            _ root: TSWMaterialXXMLNode,
            createNode: @escaping (TSWMaterialXXMLNode, String) -> TSWMaterialXXMLNode,
            addNode: @escaping (TSWMaterialXXMLNode) -> Void,
        ) -> TSWMaterialXXMLNode {
            let result = (root.value).parseMaterialXNodeTree(
                createNode: { node, path in
                    createNode(TSWMaterialXXMLNode(value: node), path).value
                },
                addNode: { node in
                    addNode(TSWMaterialXXMLNode(value: node))
                },
            )
            return TSWMaterialXXMLNode(value: result)
        }
    }
#endif
