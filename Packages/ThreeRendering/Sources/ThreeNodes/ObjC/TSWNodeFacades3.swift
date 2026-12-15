#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    // MARK: - Renderer protocol and adapter

    @objc(TSWNodeRenderer)
    public final class TSWNodeRenderer: NSObject {
        let value: any NodeRenderer

        init(value: any NodeRenderer) {
            self.value = value
            super.init()
        }

        @objc(initWithRenderer:)
        public convenience init(renderer: TSWRenderer) {
            self.init(value: renderer.renderer)
        }

        @objc public var toneMapping: TSWToneMapping { TSWToneMapping(value: value.toneMapping) }
        @objc public var outputColorSpace: TSWColorSpace { TSWColorSpace(value: value.outputColorSpace) }
        @objc public var toneMappingExposure: Float { value.toneMappingExposure }
        @objc public var supportsTextureCompare: Bool { value.supportsTextureCompare }
        @objc public var shadowMapEnabled: Bool { value.shadowMapEnabled }
        @objc public var cacheKey: String { value.cacheKey }
        @objc(beginRender:) public func beginRender(_ scene: TSWObject3D?) { value.beginRender(scene?.object) }
        @objc(finishRender:) public func finishRender(_ scene: TSWObject3D?) { value.finishRender(scene?.object) }
        @objc public func advanceRenderFrame() { value.advanceRenderFrame() }
    }

    // MARK: - Builder support types

    @objc(TSWNodeBuilderContext)
    public final class TSWNodeBuilderContext: NSObject {
        let value: NodeBuilderContext

        init(value: NodeBuilderContext) {
            self.value = value
            super.init()
        }

        @objc public override init() {
            value = NodeBuilderContext()
            super.init()
        }

        @objc public var getOutput: ((TSWNode) -> TSWNode)? {
            get {
                guard let callback = value.getOutput else { return nil }
                return { node in TSWNode(node: callback(node.wrappedNode)) }
            }
            set {
                guard let newValue else {
                    value.getOutput = nil
                    return
                }
                value.getOutput = { node in newValue(TSWNode(node: node)).wrappedNode }
            }
        }

        @objc public var hasOutputCallback: Bool { value.getOutput != nil }

        @objc(setOutputCallback:)
        public func setOutputCallback(_ callback: ((TSWNode) -> TSWNode)?) {
            if let callback {
                value.getOutput = { node in callback(TSWNode(node: node)).wrappedNode }
            } else {
                value.getOutput = nil
            }
        }

        @objc(resolveOutput:) public func resolveOutput(_ node: TSWNode) -> TSWNode {
            TSWNode(node: value.resolveOutput(node.wrappedNode))
        }
    }

    @objc(TSWNodeBuilderUniform)
    public final class TSWNodeBuilderUniform: NSObject {
        let value: NodeBuilderUniform

        init(value: NodeBuilderUniform) {
            self.value = value
            super.init()
        }

        @objc(initWithName:type:stage:node:uniformNode:)
        public init(
            name: String,
            type: String,
            stage: String,
            node: TSWNodeUniform?,
            uniformNode: TSWUniformNode?,
        ) {
            value = NodeBuilderUniform(
                name: name,
                type: type,
                stage: NodeShaderStage(rawValue: stage) ?? .vertex,
                node: node?.uniform,
                uniformNode: uniformNode?.uniformNode,
            )
            super.init()
        }

        @objc public var name: String { value.name }
        @objc public var type: String { value.type }
        @objc public var stage: String { value.stage.rawValue }
        @objc public var node: TSWNodeUniform? { value.node.map(TSWNodeUniform.init(value:)) }
        @objc public var uniformNode: TSWUniformNode? {
            value.uniformNode.map(TSWUniformNode.init(uniformNode:))
        }
        @objc public var nodeUniform: TSWNodeUniform? { value.nodeUniform.map(TSWNodeUniform.init(value:)) }
    }

    @objc(TSWNodeBuilderUniforms)
    public final class TSWNodeBuilderUniforms: NSObject {
        var value: NodeBuilderUniforms

        init(value: NodeBuilderUniforms) {
            self.value = value
            super.init()
        }

        @objc public override init() {
            value = NodeBuilderUniforms()
            super.init()
        }

        @objc public var vertex: [TSWNodeBuilderUniform] {
            get { value.vertex.map(TSWNodeBuilderUniform.init(value:)) }
            set { value.vertex = newValue.map(\.value) }
        }
        @objc public var fragment: [TSWNodeBuilderUniform] {
            get { value.fragment.map(TSWNodeBuilderUniform.init(value:)) }
            set { value.fragment = newValue.map(\.value) }
        }
        @objc public var all: [TSWNodeBuilderUniform] {
            value.all.map(TSWNodeBuilderUniform.init(value:))
        }
        @objc(uniformsForStage:)
        public func uniformsForStage(_ stage: String) -> [TSWNodeBuilderUniform] {
            let parsed = NodeShaderStage(rawValue: stage) ?? .vertex
            return value[parsed].map(TSWNodeBuilderUniform.init(value:))
        }
    }

    @objc(TSWNodeBuilderUniformGroup)
    public final class TSWNodeBuilderUniformGroup: NSObject {
        let value: NodeBuilderUniformGroup

        init(value: NodeBuilderUniformGroup) {
            self.value = value
            super.init()
        }

        @objc(initWithName:uniforms:)
        public init(name: String, uniforms: [TSWNodeBuilderUniform]) {
            value = NodeBuilderUniformGroup(name: name, uniforms: uniforms.map(\.value))
            super.init()
        }

        @objc public var name: String { value.name }
        @objc public var uniforms: [TSWNodeBuilderUniform] {
            get { value.uniforms.map(TSWNodeBuilderUniform.init(value:)) }
            set { value.uniforms = newValue.map(\.value) }
        }
    }

    @objc(TSWNodeBufferAttribute)
    public final class TSWNodeBufferAttribute: NSObject {
        let value: NodeBufferAttribute

        init(value: NodeBufferAttribute) {
            self.value = value
            super.init()
        }

        @objc(initWithName:node:attribute:)
        public init(name: String, node: TSWNode?, attribute: TSWBufferAttribute?) {
            value = NodeBufferAttribute(
                name: GeometryAttributeName(name),
                node: node?.wrappedNode,
                attribute: attribute?.attribute,
            )
            super.init()
        }

        @objc public var name: String { value.name.rawValue }
        @objc public var node: TSWNode? { value.node.map(TSWNode.init(node:)) }
        @objc public var attribute: TSWBufferAttribute? {
            (value.attribute as? BufferAttribute).map(TSWBufferAttribute.init(attribute:))
        }
    }

    @objc(TSWNodeUniformsGroup)
    public final class TSWNodeUniformsGroup: NSObject {
        let value: UniformsGroup

        init(value: UniformsGroup) {
            self.value = value
            super.init()
        }

        @objc public override init() {
            value = UniformsGroup()
            super.init()
        }

        @objc public var name: String {
            get { value.name }
            set { value.name = newValue }
        }
        @objc public var uniformCount: Int { value.uniforms.count }
        @objc public func dispose() { value.dispose() }
    }

    // MARK: - Native node wrappers

    @objc(TSWNodeShadowNode)
    public final class TSWNodeShadowNode: TSWNode {
        var shadowNode: NodeShadowNode { wrappedNode as! NodeShadowNode }

        init(shadowNode: NodeShadowNode) {
            super.init(node: shadowNode)
        }

        @objc(initWithLight:)
        public init(light: TSWObject3D?) {
            super.init(node: NodeShadowNode(light: light?.object))
        }

        @objc public override init() {
            super.init(node: NodeShadowNode())
        }

        @objc public var isShadowNode: Bool { shadowNode.isShadowNode }
        @objc public var shadowMap: TSWRenderTarget? {
            get { shadowNode.shadowMap.map(TSWRenderTarget.init(value:)) }
            set { shadowNode.shadowMap = newValue?.value }
        }
        @objc public var depthTexture: TSWRenderTargetTexture? {
            get { shadowNode.depthTexture.map(TSWRenderTargetTexture.init(value:)) }
            set { shadowNode.depthTexture = newValue?.value }
        }
        @objc public var bias: Float {
            get { shadowNode.bias }
            set { shadowNode.bias = newValue }
        }
        @objc public var normalBias: Float {
            get { shadowNode.normalBias }
            set { shadowNode.normalBias = newValue }
        }
        @objc public var radius: Float {
            get { shadowNode.radius }
            set { shadowNode.radius = newValue }
        }
        @objc public var intensity: Float {
            get { shadowNode.intensity }
            set { shadowNode.intensity = newValue }
        }
        @objc public var isRendererManaged: Bool { shadowNode.isRendererManaged }
        @objc public var light: TSWObject3D? {
            get { shadowNode.light.map(TSWObject3D.init(object:)) }
            set { shadowNode.light = newValue?.object }
        }
        @objc(setupRenderTargetWithShadowMap:depthTexture:)
        public func setupRenderTarget(shadowMap: TSWRenderTarget?, depthTexture: TSWRenderTargetTexture?) {
            _ = shadowNode.setupRenderTarget(shadowMap: shadowMap?.value, depthTexture: depthTexture?.value)
        }
        @objc(setupRenderTargetWithShadow:)
        public func setupRenderTarget(shadow: TSWLightShadow) {
            _ = shadowNode.setupRenderTarget(shadow: shadow.value)
        }
        @objc public func makeRendererManaged() { shadowNode.makeRendererManaged() }
    }

    @objc(TSWNodePMREMNode)
    public final class TSWNodePMREMNode: TSWNode {
        var pmremNode: NodePMREMNode { wrappedNode as! NodePMREMNode }

        init(pmremNode: NodePMREMNode) {
            super.init(node: pmremNode)
        }

        @objc(initWithTexture:environmentTexture:)
        public init(texture: TSWTexture, environmentTexture: TSWTexture?) {
            super.init(node: NodePMREMNode(texture: texture.texture, environmentTexture: environmentTexture?.texture))
        }

        @objc(initWithTexture:)
        public convenience init(texture: TSWTexture) {
            self.init(texture: texture, environmentTexture: nil)
        }

        @objc public var texture: TSWTexture { TSWTexture(texture: pmremNode.texture) }
        @objc public var environmentTexture: TSWTexture? {
            get { pmremNode.environmentTexture.map(TSWTexture.init(texture:)) }
            set { pmremNode.environmentTexture = newValue?.texture }
        }
        @objc public var usesRendererPMREM: Bool { pmremNode.usesRendererPMREM }
        @discardableResult
        @objc public func connectRendererGeneratorIfNeeded() -> Bool {
            pmremNode.connectRendererGeneratorIfNeeded()
        }
    }

    @objc(TSWNodeFogNode)
    public final class TSWNodeFogNode: TSWNode {
        @objc public static let linear = NodeFogNode.Kind.linear.rawValue
        @objc public static let exp2 = NodeFogNode.Kind.exp2.rawValue

        var fogNode: NodeFogNode { wrappedNode as! NodeFogNode }

        init(fogNode: NodeFogNode) {
            super.init(node: fogNode)
        }

        @objc(initWithKind:color:near:far:density:)
        public init(kind: String, color: TSWColor, near: Float, far: Float, density: Float) {
            super.init(
                node: NodeFogNode(
                    kind: NodeFogNode.Kind(rawValue: kind) ?? .linear,
                    color: color.value,
                    near: near,
                    far: far,
                    density: density,
                )
            )
        }

        @objc public var kind: String { fogNode.kind.rawValue }
        @objc public var colorUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.colorUniform) }
        @objc public var nearUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.nearUniform) }
        @objc public var farUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.farUniform) }
        @objc public var densityUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.densityUniform) }
        @objc public var color: TSWColor { TSWColor(value: fogNode.color) }
        @objc public var near: Float { fogNode.near }
        @objc public var far: Float { fogNode.far }
        @objc public var density: Float { fogNode.density }
        @objc(setValuesWithColor:near:far:density:)
        public func setValues(color: TSWColor, near: Float, far: Float, density: Float) {
            fogNode.setValues(color: color.value, near: near, far: far, density: density)
        }
        @objc(applyToSnippet:builder:)
        public func apply(to baseSnippet: String, builder: TSWNodeBuilder) -> String {
            fogNode.apply(to: baseSnippet, builder: builder.builder)
        }
    }

    @objc(TSWNodeEnvironmentNode)
    public final class TSWNodeEnvironmentNode: TSWNode {
        var environmentNode: NodeEnvironmentNode { wrappedNode as! NodeEnvironmentNode }

        init(environmentNode: NodeEnvironmentNode) {
            super.init(node: environmentNode)
        }

        @objc(initWithTexture:intensity:)
        public init(texture: TSWTexture, intensity: Float) {
            super.init(node: NodeEnvironmentNode(texture: texture.texture, intensity: intensity))
        }

        @objc(initWithTexture:)
        public convenience init(texture: TSWTexture) {
            self.init(texture: texture, intensity: 1)
        }

        @objc public var texture: TSWTexture { TSWTexture(texture: environmentNode.texture) }
        @objc public var textureNode: TSWTextureNode { TSWTextureNode(textureNode: environmentNode.textureNode) }
        @objc public var isCube: Bool { environmentNode.isCube }
        @objc public var intensityUniform: TSWUniformNode {
            TSWUniformNode(uniformNode: environmentNode.intensityUniform)
        }
        @objc public var intensity: Float { environmentNode.intensity }
        @objc public func setIntensity(_ value: Float) { environmentNode.setIntensity(value) }
    }

    @objc(TSWNodeLightInfo)
    public final class TSWNodeLightInfo: NSObject {
        let value: NodeLightInfo

        init(value: NodeLightInfo) {
            self.value = value
            super.init()
        }

        @objc(initWithObject:)
        public init?(object: TSWObject3D) {
            guard let value = NodeLightInfo(object: object.object) else { return nil }
            self.value = value
            super.init()
        }

        @objc public var kind: String { value.kind.rawValue }
        @objc public var object: TSWObject3D { TSWObject3D(object: value.object) }
        @objc public var uuid: String { value.uuid }
        @objc public var color: TSWColor {
            get { TSWColor(value: value.color) }
            set { value.color = newValue.value }
        }
        @objc public var groundColor: TSWColor {
            get { TSWColor(value: value.groundColor) }
            set { value.groundColor = newValue.value }
        }
        @objc public var intensity: Float {
            get { value.intensity }
            set { value.intensity = newValue }
        }
        @objc public var position: TSWVector3 {
            get { TSWVector3(value: value.position) }
            set { value.position = newValue.value }
        }
        @objc public var direction: TSWVector3 {
            get { TSWVector3(value: value.direction) }
            set { value.direction = newValue.value }
        }
        @objc public var distance: Float {
            get { value.distance }
            set { value.distance = newValue }
        }
        @objc public var decay: Float {
            get { value.decay }
            set { value.decay = newValue }
        }
        @objc public var angle: Float {
            get { value.angle }
            set { value.angle = newValue }
        }
        @objc public var penumbra: Float {
            get { value.penumbra }
            set { value.penumbra = newValue }
        }
        @objc public var castShadow: Bool {
            get { value.castShadow }
            set { value.castShadow = newValue }
        }
        @objc public var shadowNode: TSWNodeShadowNode? {
            get { value.shadowNode.map(TSWNodeShadowNode.init(shadowNode:)) }
            set { value.shadowNode = newValue?.shadowNode }
        }
        @objc public func refresh() { value.refresh() }
    }

    @objc(TSWNodeLightsNode)
    public final class TSWNodeLightsNode: TSWNode {
        var lightsNode: NodeLightsNode { wrappedNode as! NodeLightsNode }

        init(lightsNode: NodeLightsNode) {
            super.init(node: lightsNode)
        }

        @objc public override init() {
            super.init(node: NodeLightsNode())
        }

        @objc public var lights: [TSWNodeLightInfo] {
            lightsNode.lights.map(TSWNodeLightInfo.init(value:))
        }
        @objc public var shadowNodes: [TSWNodeShadowNode] {
            lightsNode.shadowNodes.map(TSWNodeShadowNode.init(shadowNode:))
        }
        @objc public var ambientColorUniform: TSWUniformNode {
            TSWUniformNode(uniformNode: lightsNode.ambientColorUniform)
        }
        @objc public var uniformNodes: [TSWUniformNode] {
            lightsNode.uniformNodes.map(TSWUniformNode.init(uniformNode:))
        }
        @objc public var ambientLights: [TSWNodeLightInfo] {
            lightsNode.ambientLights.map(TSWNodeLightInfo.init(value:))
        }
        @objc public var directionalLights: [TSWNodeLightInfo] {
            lightsNode.directionalLights.map(TSWNodeLightInfo.init(value:))
        }
        @objc public var pointLights: [TSWNodeLightInfo] {
            lightsNode.pointLights.map(TSWNodeLightInfo.init(value:))
        }
        @objc public var spotLights: [TSWNodeLightInfo] {
            lightsNode.spotLights.map(TSWNodeLightInfo.init(value:))
        }
        @objc public var hemisphereLights: [TSWNodeLightInfo] {
            lightsNode.hemisphereLights.map(TSWNodeLightInfo.init(value:))
        }
        @objc(setLights:)
        public func setLights(_ lights: [TSWObject3D]) {
            lightsNode.setLights(lights.map(\.object))
        }
    }

    @objc(TSWNodeValueNode)
    public final class TSWNodeValueNode: TSWNode {
        var valueNode: NodeValueNode { wrappedNode as! NodeValueNode }

        init(valueNode: NodeValueNode) {
            super.init(node: valueNode)
        }

        @objc(initWithSnippet:nodeType:)
        public init(snippet: String, nodeType: String) {
            super.init(node: NodeValueNode(snippet, nodeType: nodeType))
        }

        @objc(initWithSnippet:)
        public convenience init(snippet: String) {
            self.init(snippet: snippet, nodeType: "vec4")
        }

        @objc public var snippet: String { valueNode.snippet }
        @objc public var valueNodeType: String { valueNode.valueNodeType }
    }

    @objc(TSWNodeOutputNode)
    public final class TSWNodeOutputNode: TSWNode {
        var outputNode: NodeOutputNode { wrappedNode as! NodeOutputNode }

        init(outputNode: NodeOutputNode) {
            super.init(node: outputNode)
        }

        @objc(initWithNode:toneMapping:outputColorSpace:exposure:)
        public init(
            node wrapped: TSWNode,
            toneMapping: TSWToneMapping,
            outputColorSpace: TSWColorSpace,
            exposure: Float,
        ) {
            super.init(
                node: NodeOutputNode(
                    node: wrapped.wrappedNode,
                    toneMapping: toneMapping.value,
                    outputColorSpace: outputColorSpace.value,
                    exposure: exposure,
                )
            )
        }

        @objc(initWithNode:toneMapping:outputColorSpace:)
        public convenience init(node wrapped: TSWNode, toneMapping: TSWToneMapping, outputColorSpace: TSWColorSpace) {
            self.init(node: wrapped, toneMapping: toneMapping, outputColorSpace: outputColorSpace, exposure: 1)
        }

        @objc public var node: TSWNode { TSWNode(node: outputNode.node) }
        @objc public var toneMapping: TSWToneMapping { TSWToneMapping(value: outputNode.toneMapping) }
        @objc public var outputColorSpace: TSWColorSpace { TSWColorSpace(value: outputNode.outputColorSpace) }
        @objc public var exposure: Float { outputNode.exposure }
    }

    @objc(TSWNodeMaterialOutputNode)
    public final class TSWNodeMaterialOutputNode: TSWNode {
        var materialOutputNode: NodeMaterialOutputNode { wrappedNode as! NodeMaterialOutputNode }

        init(materialOutputNode: NodeMaterialOutputNode) {
            super.init(node: materialOutputNode)
        }

        @objc(initWithMaterial:originalFragmentNode:fogNode:context:)
        public init(
            material: TSWNodeMaterial,
            originalFragmentNode: TSWNode?,
            fogNode: TSWNodeFogNode?,
            context: TSWNodeBuilderContext,
        ) {
            super.init(
                node: NodeMaterialOutputNode(
                    material: material.nodeMaterial,
                    originalFragmentNode: originalFragmentNode?.wrappedNode,
                    fogNode: fogNode?.fogNode,
                    context: context.value,
                )
            )
        }

        @objc public var material: TSWNodeMaterial? {
            get { materialOutputNode.material.map(TSWNodeMaterial.init(nodeMaterial:)) }
            set { materialOutputNode.material = newValue?.nodeMaterial }
        }
        @objc public var originalFragmentNode: TSWNode? {
            materialOutputNode.originalFragmentNode.map(TSWNode.init(node:))
        }
        @objc public var fogNode: TSWNodeFogNode? {
            materialOutputNode.fogNode.map(TSWNodeFogNode.init(fogNode:))
        }
        @objc public var context: TSWNodeBuilderContext {
            TSWNodeBuilderContext(value: materialOutputNode.context)
        }
    }

    // MARK: - Program and parameter types

    @objc(TSWNodeProgram)
    public final class TSWNodeProgram: NSObject {
        let value: NodeProgram

        init(value: NodeProgram) {
            self.value = value
            super.init()
        }

        @objc(initWithCacheKey:program:)
        public init(cacheKey: String, program: TSWNodeShaderProgram) {
            value = NodeProgram(cacheKey: cacheKey, program: program.value)
            super.init()
        }

        @objc public var id: Int { value.id }
        @objc public var cacheKey: String { value.cacheKey }
        @objc public var program: TSWNodeShaderProgram { TSWNodeShaderProgram(value: value.program) }
        @objc public var source: String { value.source }
        @objc public var vertexFunction: String { value.vertexFunction }
        @objc public var fragmentFunction: String { value.fragmentFunction }
        @objc public var uniformNames: [String] { value.uniformNames }
        @objc public var uniformBindings: [TSWNodeUniformBinding] {
            value.uniformBindings.map(TSWNodeUniformBinding.init(value:))
        }
        @objc public var textureBindings: [TSWNodeTextureBinding] {
            value.textureBindings.map(TSWNodeTextureBinding.init(value:))
        }
    }

    @objc(TSWNodeShaderParameters)
    public final class TSWNodeShaderParameters: NSObject {
        let value: NodeShaderParameters

        init(value: NodeShaderParameters) {
            self.value = value
            super.init()
        }

        @objc public override init() {
            value = NodeShaderParameters()
            super.init()
        }

        @objc public var program: TSWNodeProgram? {
            get { value.program.map(TSWNodeProgram.init(value:)) }
            set { value.program = newValue?.value }
        }
        @objc public var shaderProgram: TSWNodeShaderProgram? {
            get { value.shaderProgram.map(TSWNodeShaderProgram.init(value:)) }
            set { value.shaderProgram = newValue?.value }
        }
        @objc public var metalSource: String {
            get { value.metalSource }
            set { value.metalSource = newValue }
        }
        @objc public var vertexFunction: String {
            get { value.vertexFunction }
            set { value.vertexFunction = newValue }
        }
        @objc public var fragmentFunction: String {
            get { value.fragmentFunction }
            set { value.fragmentFunction = newValue }
        }
        @objc public var uniforms: [String: TSWNodeUniform] {
            get { value.uniforms.mapValues(TSWNodeUniform.init(value:)) }
            set { value.uniforms = newValue.mapValues(\.uniform) }
        }
        @objc public var uniformsList: [String] {
            get { value.uniformsList }
            set { value.uniformsList = newValue }
        }
        @objc public var uniformsGroups: [TSWNodeUniformsGroup] {
            get { value.uniformsGroups.map(TSWNodeUniformsGroup.init(value:)) }
            set { value.uniformsGroups = newValue.map(\.value) }
        }
        @objc public var bufferAttributes: [TSWNodeBufferAttribute] {
            get { value.bufferAttributes.map(TSWNodeBufferAttribute.init(value:)) }
            set { value.bufferAttributes = newValue.map(\.value) }
        }
        @objc public var outputNode: TSWNode? {
            get { value.outputNode.map(TSWNode.init(node:)) }
            set { value.outputNode = newValue?.wrappedNode }
        }
        @objc public var fogNode: TSWNodeFogNode? {
            get { value.fogNode.map(TSWNodeFogNode.init(fogNode:)) }
            set { value.fogNode = newValue?.fogNode }
        }
        @objc public var environmentNode: TSWNodeEnvironmentNode? {
            get { value.environmentNode.map(TSWNodeEnvironmentNode.init(environmentNode:)) }
            set { value.environmentNode = newValue?.environmentNode }
        }
        @objc public var lightsNode: TSWNodeLightsNode? {
            get { value.lightsNode.map(TSWNodeLightsNode.init(lightsNode:)) }
            set { value.lightsNode = newValue?.lightsNode }
        }
        @objc public var geometry: TSWGeometry? {
            get { value.geometry.map(TSWGeometry.init(geometry:)) }
            set { value.geometry = newValue?.geometry }
        }
    }

    @objc(TSWNodeMaterialProperties)
    public final class TSWNodeMaterialProperties: NSObject {
        let value: NodeMaterialProperties

        init(value: NodeMaterialProperties) {
            self.value = value
            super.init()
        }

        @objc public override init() {
            value = NodeMaterialProperties()
            super.init()
        }

        @objc public var uniforms: [String: TSWNodeUniform] {
            get { value.uniforms.mapValues(TSWNodeUniform.init(value:)) }
            set { value.uniforms = newValue.mapValues(\.uniform) }
        }
        @objc public var uniformsList: [String] {
            get { value.uniformsList }
            set { value.uniformsList = newValue }
        }
        @objc public var uniformsGroups: [TSWNodeUniformsGroup] {
            get { value.uniformsGroups.map(TSWNodeUniformsGroup.init(value:)) }
            set { value.uniformsGroups = newValue.map(\.value) }
        }
        @objc public var currentProgram: Any? {
            get { value.currentProgram }
            set { value.currentProgram = newValue as? AnyHashable }
        }
        @objc public var currentProgramKey: String? {
            value.currentProgram.map { String(describing: $0) }
        }
        @objc public var program: TSWNodeProgram? {
            get { value.program.map(TSWNodeProgram.init(value:)) }
            set { value.program = newValue?.value }
        }
        @objc public var shaderProgram: TSWNodeShaderProgram? {
            get { value.shaderProgram.map(TSWNodeShaderProgram.init(value:)) }
            set { value.shaderProgram = newValue?.value }
        }
        @objc public var builder: TSWNodeBuilder? {
            get { value.builder.map(TSWNodeBuilder.init(builder:)) }
            set { value.builder = newValue?.builder }
        }
        @objc public var needsUpdate: Bool {
            get { value.needsUpdate }
            set { value.needsUpdate = newValue }
        }
    }

    @objc(TSWNodeCachedProgram)
    public final class TSWNodeCachedProgram: NSObject {
        let value: NodeCachedProgram

        init(value: NodeCachedProgram) {
            self.value = value
            super.init()
        }

        @objc(
            initWithProgramKey:
            builder:
            program:
            uniformsGroups:
            uniforms:
            uniformsList:
            updateNodes:
            outputNode:
            fogNode:
            environmentNode:
            lightsNode:
        )
        public init(
            programKey: String,
            builder: TSWNodeBuilder,
            program: TSWNodeProgram?,
            uniformsGroups: [TSWNodeUniformsGroup],
            uniforms: [String: TSWNodeUniform],
            uniformsList: [String],
            updateNodes: [TSWNode],
            outputNode: TSWNode?,
            fogNode: TSWNodeFogNode?,
            environmentNode: TSWNodeEnvironmentNode?,
            lightsNode: TSWNodeLightsNode?,
        ) {
            value = NodeCachedProgram(
                programKey: AnyHashable(programKey),
                builder: builder.builder,
                program: program?.value,
                uniformsGroups: uniformsGroups.map(\.value),
                uniforms: uniforms.mapValues(\.uniform),
                uniformsList: uniformsList,
                updateNodes: updateNodes.map(\.wrappedNode),
                outputNode: outputNode?.wrappedNode,
                fogNode: fogNode?.fogNode,
                environmentNode: environmentNode?.environmentNode,
                lightsNode: lightsNode?.lightsNode,
            )
            super.init()
        }

        @objc public var programKey: String { String(describing: value.programKey) }
        @objc public var builder: TSWNodeBuilder { TSWNodeBuilder(builder: value.builder) }
        @objc public var program: TSWNodeProgram? { value.program.map(TSWNodeProgram.init(value:)) }
        @objc public var uniformsGroups: [TSWNodeUniformsGroup] {
            value.uniformsGroups.map(TSWNodeUniformsGroup.init(value:))
        }
        @objc public var uniforms: [String: TSWNodeUniform] {
            get { value.uniforms.mapValues(TSWNodeUniform.init(value:)) }
            set { value.uniforms = newValue.mapValues(\.uniform) }
        }
        @objc public var uniformsList: [String] {
            get { value.uniformsList }
            set { value.uniformsList = newValue }
        }
        @objc public var updateNodes: [TSWNode] { value.updateNodes.map(TSWNode.init(node:)) }
        @objc public var outputNode: TSWNode? { value.outputNode.map(TSWNode.init(node:)) }
        @objc public var fogNode: TSWNodeFogNode? {
            value.fogNode.map(TSWNodeFogNode.init(fogNode:))
        }
        @objc public var environmentNode: TSWNodeEnvironmentNode? {
            value.environmentNode.map(TSWNodeEnvironmentNode.init(environmentNode:))
        }
        @objc public var lightsNode: TSWNodeLightsNode? {
            value.lightsNode.map(TSWNodeLightsNode.init(lightsNode:))
        }
    }

    @objc(TSWNodeRenderFrame)
    public final class TSWNodeRenderFrame: NSObject {
        let value: NodeRenderFrame

        init(value: NodeRenderFrame) {
            self.value = value
            super.init()
        }

        @objc(initWithSceneContext:camera:)
        public init(sceneContext: TSWNodeSceneContext, camera: TSWObject3D) {
            value = NodeRenderFrame(sceneContext: sceneContext.value, camera: camera.object)
            super.init()
        }

        @objc public var sceneContext: TSWNodeSceneContext {
            TSWNodeSceneContext(value: value.sceneContext)
        }
        @objc public var camera: TSWObject3D { TSWObject3D(object: value.camera) }
    }

    @objc(TSWNodeSceneContext)
    public final class TSWNodeSceneContext: NSObject {
        let value: NodeSceneContext

        init(value: NodeSceneContext) {
            self.value = value
            super.init()
        }

        @objc(initWithScene:renderer:)
        public init(scene: TSWObject3D, renderer: TSWNodeRenderer?) {
            value = NodeSceneContext(scene: scene.object, renderer: renderer?.value)
            super.init()
        }

        @objc(initWithScene:)
        public convenience init(scene: TSWObject3D) {
            self.init(scene: scene, renderer: nil)
        }

        @objc public var scene: TSWObject3D { TSWObject3D(object: value.scene) }
        @objc public var renderer: TSWNodeRenderer? {
            get { value.renderer.map(TSWNodeRenderer.init(value:)) }
            set { value.renderer = newValue?.value }
        }
        @objc public var lightsNode: TSWNodeLightsNode {
            TSWNodeLightsNode(lightsNode: value.lightsNode)
        }
        @objc public var fogNode: TSWNodeFogNode? {
            get { value.fogNode.map(TSWNodeFogNode.init(fogNode:)) }
            set { value.fogNode = newValue?.fogNode }
        }
        @objc public var environmentNode: TSWNodeEnvironmentNode? {
            get { value.environmentNode.map(TSWNodeEnvironmentNode.init(environmentNode:)) }
            set { value.environmentNode = newValue?.environmentNode }
        }
        @objc public var prevFog: Any? {
            get { value.prevFog }
            set { value.prevFog = newValue as AnyObject? }
        }
        @objc public var prevEnvironment: TSWTexture? {
            get { value.prevEnvironment.map(TSWTexture.init(texture:)) }
            set { value.prevEnvironment = newValue?.texture }
        }
        @objc public func getCacheKey() -> Int { value.getCacheKey() }
        @objc public func update() { value.update() }
        @objc public func getFogNode() -> TSWNodeFogNode? {
            value.getFogNode().map(TSWNodeFogNode.init(fogNode:))
        }
        @objc public func getEnvironmentNode() -> TSWNodeEnvironmentNode? {
            value.getEnvironmentNode().map(TSWNodeEnvironmentNode.init(environmentNode:))
        }
        @objc public func refreshLightsFromScene() { value.refreshLightsFromScene() }
    }

    @objc(TSWNodesHandler)
    public final class TSWNodesHandler: NSObject {
        let value: NodesHandler

        @objc public override init() {
            value = NodesHandler()
            super.init()
        }

        init(value: NodesHandler) {
            self.value = value
            super.init()
        }

        @objc public var nodeFrame: TSWNodeFrame { TSWNodeFrame(value: value.nodeFrame) }
        @objc public var renderer: TSWNodeRenderer? {
            value.renderer.map(TSWNodeRenderer.init(value:))
        }
        @objc public var sceneContextCount: Int { value.sceneContexts.count }
        @objc public var programCacheMaterialCount: Int { value.programCache.count }
        @objc public var renderStack: [TSWNodeRenderFrame] {
            value.renderStack.map(TSWNodeRenderFrame.init(value:))
        }

        @objc(setRenderer:) public func setRenderer(_ renderer: TSWNodeRenderer?) {
            value.setRenderer(renderer?.value)
        }
        @objc(hasCompatibility:) public func hasCompatibility(_ name: String) -> Bool {
            guard let compatibility = Compatibility(rawValue: name) else { return false }
            return value.hasCompatibility(compatibility)
        }
        @objc public func getCacheKey() -> String { value.getCacheKey() }
        @objc(setCacheKey:) public func setCacheKey(_ cacheKey: String?) { value.setCacheKey(cacheKey) }
        @objc public func customProgramCacheKey() -> String { value.customProgramCacheKey() }
        @objc(customProgramCacheKeyForNodeMaterial:)
        public func customProgramCacheKey(for material: TSWNodeMaterial) -> String {
            value.customProgramCacheKey(for: material.nodeMaterial)
        }
        @objc(customProgramCacheKeyForMaterial:)
        public func customProgramCacheKey(for material: TSWMaterial) -> String {
            value.customProgramCacheKey(for: material.material)
        }
        @objc(getObjectHash:) public func getObjectHash(_ object: TSWObject3D?) -> String {
            value.getObjectHash(object?.object)
        }
        @objc(getOutputCallback:) public func getOutputCallback(_ outputNode: TSWNode) -> TSWNode {
            TSWNode(node: value.getOutputCallback(outputNode.wrappedNode))
        }
        @objc(onDisposeMaterialCallback:) public func onDisposeMaterialCallback(_ material: TSWMaterial) {
            value.onDisposeMaterialCallback(material.material)
        }
        @objc(onBeforeRenderCallbackWithRenderer:scene:camera:geometry:object:)
        public func onBeforeRenderCallback(
            renderer: Any?,
            scene: Any?,
            camera: Any?,
            geometry: Any?,
            object: Any?,
        ) {
            value.onBeforeRenderCallback(
                renderer: renderer,
                scene: scene,
                camera: camera,
                geometry: geometry,
                object: object,
            )
        }
        @objc(renderStartWithScene:camera:targetScene:)
        public func renderStart(scene: TSWObject3D, camera: TSWObject3D, targetScene: TSWObject3D?) {
            value.renderStart(scene: scene.object, camera: camera.object, targetScene: targetScene?.object)
        }
        @objc(renderStartWithScene:camera:)
        public func renderStart(scene: TSWObject3D, camera: TSWObject3D) {
            value.renderStart(scene.object, camera: camera.object)
        }
        @objc(updateLights:) public func updateLights(_ lights: [TSWObject3D]) {
            value.updateLights(lights.map(\.object))
        }
        @objc public func renderEnd() { value.renderEnd() }
        @objc(setObject:nodeMaterial:)
        public func setObject(_ object: TSWObject3D?, nodeMaterial: TSWNodeMaterial) {
            value.setObject(object?.object, material: nodeMaterial.nodeMaterial)
        }
        @objc(setObject:material:)
        public func setObject(_ object: TSWObject3D?, material: TSWMaterial) {
            value.setObject(object?.object, material: material.material)
        }
        @discardableResult
        @objc(buildMaterial:object:parameters:)
        public func build(
            material: TSWNodeMaterial,
            object: TSWObject3D?,
            parameters: TSWNodeShaderParameters,
        ) -> TSWNodeBuilder {
            TSWNodeBuilder(
                builder: value.build(
                    material: material.nodeMaterial,
                    object: object?.object,
                    parameters: parameters.value,
                )
            )
        }
        @discardableResult
        @objc(buildBaseMaterial:object:parameters:)
        public func build(
            material: TSWMaterial,
            object: TSWObject3D?,
            parameters: TSWNodeShaderParameters,
        ) -> TSWNodeBuilder? {
            value.build(material: material.material, object: object?.object, parameters: parameters.value)
                .map(TSWNodeBuilder.init(builder:))
        }
        @objc(updateGeometryAttributesWithBuilder:geometry:)
        public func updateGeometryAttributes(builder: TSWNodeBuilder, geometry: TSWGeometry?) {
            value.updateGeometryAttributes(builder: builder.builder, geometry: geometry?.geometry)
        }
        @objc(updateShaderParametersWithBuilder:parameters:)
        public func updateShaderParameters(builder: TSWNodeBuilder, parameters: TSWNodeShaderParameters) {
            value.updateShaderParameters(builder: builder.builder, parameters: parameters.value)
        }
        @objc(collectUniformsGroupsWithBuilder:)
        public func collectUniformsGroups(builder: TSWNodeBuilder) -> [TSWNodeUniformsGroup] {
            value.collectUniformsGroups(builder: builder.builder).map(TSWNodeUniformsGroup.init(value:))
        }
        @objc(updateNodes:) public func updateNodes(_ updateNodes: [TSWNode]) {
            value.updateNodes(updateNodes.map(\.wrappedNode))
        }
        @objc(onUpdateProgramMaterial:program:materialProperties:)
        public func onUpdateProgram(
            material: TSWNodeMaterial,
            program: TSWNodeProgram,
            materialProperties: TSWNodeMaterialProperties,
        ) {
            value.onUpdateProgram(
                material: material.nodeMaterial,
                program: program.value,
                materialProperties: materialProperties.value,
            )
        }
        @objc(onUpdateProgramMaterial:programName:materialProperties:)
        public func onUpdateProgram(
            material: TSWNodeMaterial,
            programName: String,
            materialProperties: TSWNodeMaterialProperties,
        ) {
            value.onUpdateProgram(
                material: material.nodeMaterial,
                program: AnyHashable(programName),
                materialProperties: materialProperties.value,
            )
        }
        @objc public func updateRenderFrame() { value.updateRenderFrame() }
        @objc public func dispose() { value.dispose() }
        @objc(generateUniformsListWithProgram:uniforms:)
        public func generateUniformsList(
            program: TSWNodeShaderProgram?,
            uniforms: [String: TSWNodeUniform],
        ) -> [String] {
            value.generateUniformsList(
                program: program?.value,
                uniforms: uniforms.mapValues(\.uniform),
            )
        }
    }
#endif
