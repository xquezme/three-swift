import Foundation
extension MaterialXXMLNode {
    /// Creates a validator that checks MaterialX node inputs against resolved node definitions.
    ///
    /// The returned closure walks the XML node tree, reports unknown inputs and input type
    /// mismatches to the supplied ``MaterialXLog``, and recurses through `materialx`,
    /// `nodegraph`, and nested node elements.
    ///
    /// ```js
    /// const validate = createStrictInterfaceValidator();
    /// validate( rootNode, log );
    /// ```
    ///
    /// ```swift
    /// let validate = MaterialXXMLNode.strictInterfaceValidator()
    /// validate(rootNode, log)
    /// ```
    public static func strictInterfaceValidator() -> (MaterialXXMLNode, MaterialXLog) -> Void {
        { rootNode, log in
            (rootNode).validateMaterialXNodeInputs(log: log)
        }
    }
}

extension MaterialXXMLNode {
    fileprivate func validateMaterialXNodeInputs(log: MaterialXLog) {
        if self.element == "materialx" {
            for child in self.children { (child).validateMaterialXNodeInputs(log: log) }
            return
        }
        if self.element == "input" || self.element == "output" { return }
        if self.element == "nodegraph" {
            for child in self.children { (child).validateMaterialXNodeInputs(log: log) }
            return
        }

        let nodeName = self.getAttribute("name")
        let nodeDef = MaterialXNodeDefs.resolveNodeDef(self)

        if let nodeDef {
            for child in self.children where child.element == "input" {
                guard let inputName = child.getAttribute("name") else { continue }
                guard let declared = nodeDef.inputs[inputName] else {
                    log.add(
                        MaterialXLogCodes.unknownInput,
                        message:
                            "Node interface error: Input '\(inputName)' doesn't match declaration: \(self.materialXFormatNode())",
                        nodeName: nodeName,
                    )
                    continue
                }
                let hasReference =
                    child.getAttribute("noderef") != nil
                    || child.getAttribute("nodegraph") != nil
                    || child.getAttribute("interfacename") != nil
                if let childType = child.getAttribute("type"),
                    !childType.isEmpty,
                    !hasReference,
                    !((declared.type) as String?).materialXTypesCompatible(childType)
                {
                    log.add(
                        MaterialXLogCodes.typeMismatch,
                        message:
                            "Input '\(inputName)' type '\(childType)' doesn't match nodedef type '\(declared.type)' on \(self.materialXFormatNode())",
                        nodeName: nodeName,
                    )
                }
            }
        }

        for child in self.children where child.element != "input" && child.element != "output" {
            (child).validateMaterialXNodeInputs(log: log)
        }
    }
}

extension Optional where Wrapped == String {
    fileprivate func materialXTypesCompatible(_ actual: String?) -> Bool {
        guard let self, let actual else { return true }
        if self == actual { return true }
        if (self == "float" && actual == "integer") || (self == "integer" && actual == "float") {
            return true
        }
        return false
    }
}

extension MaterialXXMLNode {
    fileprivate func materialXFormatElement(_ attrNames: [String], _ tagName: String) -> String {
        var attrs: [String] = []
        for name in attrNames {
            if let value = self.getAttribute(name), !value.isEmpty {
                attrs.append("\(name)=\"\(value)\"")
            }
        }
        return "<\(tagName) \(attrs.joined(separator: " "))>"
    }
}

extension MaterialXXMLNode {
    fileprivate func materialXFormatNode() -> String {
        (self).materialXFormatElement(["name", "type", "nodedef"], self.element)
    }
}
