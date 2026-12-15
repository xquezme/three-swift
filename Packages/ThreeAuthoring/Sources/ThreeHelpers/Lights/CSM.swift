import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// The split mode used by cascaded shadow maps.
@ThreeCaseNames
public enum CSMMode: String, Sendable, CaseIterable {
    /// Logarithmic split distribution.
    case practical
    /// Uniform split distribution.
    case uniform
    /// Logarithmic split distribution tuned for perspective cameras.
    case optimized
}

/// Cascaded Shadow Maps helper for directional lights.
///
/// ```js
/// const csm = new CSM( { camera, parent, cascades: 3 } );
/// csm.update();
/// ```
///
/// ```swift
/// let csm = CSM(parameters: CSM.Options(camera: camera, parent: scene))
/// csm.update()
/// ```
public final class CSM {
    /// Construction parameters for cascaded shadow maps.
    public struct Options {
        public var camera: Camera
        public var parent: Object3D
        public var cascades: Int = 3
        public var maxFar: Float = 100000
        public var mode: CSMMode = .practical
        public var shadowMapSize: Int = 2048
        public var shadowBias: Float = 0.000001
        public var lightDirection = Vector3(0.57735027, -0.57735027, 0.57735027)
        public var lightIntensity: Float = 3
        public var lightNear: Float = 1
        public var lightFar: Float = 2000
        public var lightMargin: Float = 200
        public var customSplitsCallback: ((Int, Float, Float, inout [Float]) -> Void)?

        public init(camera: Camera, parent: Object3D) {
            self.camera = camera
            self.parent = parent
        }
    }

    public let camera: Camera
    public let parent: Object3D
    public let cascades: Int
    public let maxFar: Float
    public let mode: CSMMode
    public let shadowMapSize: Int
    public let shadowBias: Float
    public var lightDirection: Vector3
    public let lightIntensity: Float
    public let lightNear: Float
    public let lightFar: Float
    public let lightMargin: Float
    public let customSplitsCallback: ((Int, Float, Float, inout [Float]) -> Void)?
    public var fade: Bool = false
    public let mainFrustum = CSMFrustum(data: .init(webGL: true))
    public var frustums: [CSMFrustum] = []
    public var breaks: [Float] = []
    public var lights: [DirectionalLight] = []
    public var materials: [Material] = []
    public var shaders: [ObjectIdentifier: ShaderMaterial] = [:]
    private var lightTargets: [Object3D] = []
    private var removed = false

    public init(parameters: Options) {
        camera = parameters.camera
        parent = parameters.parent
        cascades = Swift.max(1, parameters.cascades)
        maxFar = parameters.maxFar
        mode = parameters.mode
        shadowMapSize = parameters.shadowMapSize
        shadowBias = parameters.shadowBias
        var normalizedDirection = parameters.lightDirection.clone()
        normalizedDirection.normalize()
        lightDirection = normalizedDirection
        lightIntensity = parameters.lightIntensity
        lightNear = parameters.lightNear
        lightFar = parameters.lightFar
        lightMargin = parameters.lightMargin
        customSplitsCallback = parameters.customSplitsCallback
        setupLights()
        update()
    }

    public convenience init(camera: Camera, parent: Object3D, cascades: Int = 3) {
        var options = Options(camera: camera, parent: parent)
        options.cascades = cascades
        self.init(parameters: options)
    }

    private func setupLights() {
        for _ in 0..<cascades {
            let light = DirectionalLight()
            light.intensity = lightIntensity
            light.castShadow = true
            light.shadow.mapSize = Vector2(Float(shadowMapSize), Float(shadowMapSize))
            light.shadow.bias = shadowBias
            if let shadowCamera = light.shadow.camera as? OrthographicCamera {
                shadowCamera.near = lightNear
                shadowCamera.far = lightFar
            }
            let target = Object3D()
            light.target = target
            parent.add(light)
            parent.add(target)
            lights.append(light)
            lightTargets.append(target)
            frustums.append(CSMFrustum(data: .init(webGL: true)))
        }
    }

    /// Updates the split breaks and shadow camera frustums from the current camera.
    public func update() {
        guard !removed else { return }
        let perspective = camera as? PerspectiveCamera
        let near = Swift.max(0.1, perspective?.near ?? 0.1)
        let far = Swift.min(maxFar, perspective?.far ?? maxFar)
        breaks = [near]
        if let callback = customSplitsCallback {
            callback(cascades, near, far, &breaks)
        } else {
            for index in 1...cascades {
                let t = Float(index) / Float(cascades)
                let split: Float
                switch mode {
                case .uniform:
                    split = near + (far - near) * t
                case .practical, .optimized:
                    split = near * Foundation.pow(far / near, t)
                }
                breaks.append(split)
            }
        }
        if breaks.count < cascades + 1 {
            let base = breaks.last ?? near
            while breaks.count < cascades + 1 {
                breaks.append(base + (far - base) * Float(breaks.count) / Float(cascades))
            }
        }
        breaks[0] = near
        breaks[cascades] = Swift.min(Swift.max(breaks[cascades], far), maxFar)
        mainFrustum.setFromProjectionMatrix(
            perspective?.projectionMatrix ?? camera.projectionMatrix,
            maxFar: breaks[cascades],
        )
        updateFrustums()
    }

    /// Rebuilds cascade shadow frustums and light transforms.
    public func updateFrustums() {
        guard !removed else { return }
        var direction = lightDirection.clone()
        direction.normalize()
        for index in 0..<cascades {
            let start = breaks[safe: index] ?? 0
            let end = breaks[safe: index + 1] ?? maxFar
            let frustum = frustums[index]
            let half = Swift.max((end - start) * 0.5, 1)
            let center = Vector3(0, 0, -(start + half))
            let corners = [
                Vector3(-half, -half, -start), Vector3(half, -half, -start),
                Vector3(-half, half, -start), Vector3(half, half, -start),
                Vector3(-half, -half, -end), Vector3(half, -half, -end),
                Vector3(-half, half, -end), Vector3(half, half, -end),
            ]
            for i in 0..<4 {
                frustum.vertices.near[i].copy(corners[i])
                frustum.vertices.far[i].copy(corners[i + 4])
            }
            let light = lights[index]
            var position = center.clone()
            var offset = direction.clone()
            offset.multiplyScalar(lightMargin)
            position.sub(offset)
            light.position.copy(position)
            lightTargets[index].position.copy(center)
            lightTargets[index].updateMatrixWorld()
            if let shadowCamera = light.shadow.camera as? OrthographicCamera {
                shadowCamera.near = lightNear
                shadowCamera.far = Swift.max(lightFar, lightMargin + half * 2)
                shadowCamera.updateProjectionMatrix()
                shadowCamera.updateMatrixWorld()
            }
        }
    }

    /// Registers a material for cascade shadow shader support.
    public func setupMaterial(_ material: Material) {
        if !materials.contains(where: { $0 === material }) {
            materials.append(material)
        }
        shaders[ObjectIdentifier(material)] = CSMShader.lightMaterial()
        material.needsUpdate = true
    }

    /// Removes generated lights and targets from the parent.
    public func remove() {
        for light in lights {
            parent.remove(light)
            parent.remove(light.target)
        }
        removed = true
    }

    /// Disposes generated lights and material references.
    public func dispose() {
        remove()
        lights.removeAll()
        lightTargets.removeAll()
        frustums.removeAll()
        materials.removeAll()
        shaders.removeAll()
    }
}

extension Array {
    fileprivate subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
