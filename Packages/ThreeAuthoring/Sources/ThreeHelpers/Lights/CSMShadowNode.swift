import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// Cascaded shadow map node data for directional lights.
///
/// ```js
/// const shadowNode = new CSMShadowNode( light, { cascades: 4 } );
/// ```
///
/// ```swift
/// let shadowNode = CSMShadowNode(light: light)
/// ```
public final class CSMShadowNode {
    /// Construction options for the shadow node.
    public struct Options {
        public var cascades: Int = 3
        public var maxFar: Float = 100000
        public var mode: CSMMode = .practical
        public var lightMargin: Float = 200
        public var customSplitsCallback: ((Int, Float, Float, inout [Float]) -> Void)?

        public init() {}
    }

    public let light: DirectionalLight
    public var camera: PerspectiveCamera?
    public let cascades: Int
    public let maxFar: Float
    public let mode: CSMMode
    public let lightMargin: Float
    public let customSplitsCallback: ((Int, Float, Float, inout [Float]) -> Void)?
    public var fade: Bool = false
    public var breaks: [Float] = []
    public var mainFrustum: CSMFrustum?
    public var frustums: [CSMFrustum] = []
    public var lights: [DirectionalLight] = []
    public var cascadesVector: [Vector2] = []
    private var disposed = false

    public init(light: DirectionalLight, data: Options = Options()) {
        self.light = light
        cascades = Swift.max(1, data.cascades)
        maxFar = data.maxFar
        mode = data.mode
        lightMargin = data.lightMargin
        customSplitsCallback = data.customSplitsCallback
    }

    /// Initializes cascade lights, breaks, and frustums for the given camera.
    public func setup(camera: PerspectiveCamera) {
        self.camera = camera
        mainFrustum = CSMFrustum(data: .init(maxFar: maxFar))
        if lights.count != cascades {
            lights = (0..<cascades).map { _ in
                let child = DirectionalLight()
                child.intensity = light.intensity
                child.color.copy(light.color)
                child.castShadow = true
                return child
            }
            frustums = (0..<cascades).map { _ in CSMFrustum() }
            cascadesVector = (0..<cascades).map { _ in Vector2() }
        }
        updateFrustums()
    }

    /// Recomputes cascade breaks, bounds, and light frustums.
    public func updateFrustums() {
        guard !disposed, let camera else { return }
        let near = Swift.max(0.1, camera.near)
        let far = Swift.min(maxFar, camera.far)
        breaks = [near]
        if let callback = customSplitsCallback {
            callback(cascades, near, far, &breaks)
        } else {
            for index in 1...cascades {
                let t = Float(index) / Float(cascades)
                let split: Float =
                    mode == .uniform
                    ? near + (far - near) * t
                    : near * Foundation.pow(far / near, t)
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
        mainFrustum?.setFromProjectionMatrix(camera.projectionMatrix, maxFar: breaks[cascades])
        mainFrustum?.split(breaks, target: &frustums)
        if frustums.count > cascades { frustums = Array(frustums.prefix(cascades)) }
        var direction = light.position.clone()
        direction.sub(light.target.position)
        if direction.length() < 0.0001 { direction.set(0, -1, 0) }
        direction.normalize()
        for index in 0..<cascades {
            let start = breaks[index]
            let end = breaks[index + 1]
            let center = Vector3(0, 0, -(start + end) * 0.5)
            let radius = (end - start) * 0.5
            var position = center.clone()
            var offset = direction.clone()
            offset.multiplyScalar(lightMargin)
            position.sub(offset)
            let shadowLight = lights[index]
            shadowLight.position.copy(position)
            shadowLight.target.position.copy(center)
            shadowLight.target.updateMatrixWorld()
            if let shadowCamera = shadowLight.shadow.camera as? OrthographicCamera {
                shadowCamera.near = Swift.max(0.1, lightMargin - radius)
                shadowCamera.far = lightMargin + radius
                shadowCamera.updateProjectionMatrix()
                shadowCamera.updateMatrixWorld()
            }
            cascadesVector[index] = Vector2(start, end)
        }
    }

    /// Releases generated cascade lights and frustums.
    public func dispose() {
        guard !disposed else { return }
        disposed = true
        lights.removeAll()
        frustums.removeAll()
        cascadesVector.removeAll()
        breaks.removeAll()
        mainFrustum = nil
        camera = nil
    }
}
