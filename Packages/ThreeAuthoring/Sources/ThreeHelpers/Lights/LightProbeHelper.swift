import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// Renders a sphere that visualizes the irradiance of a light probe.
///
/// ```js
/// const helper = new LightProbeHelper( lightProbe );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = LightProbeHelper(lightProbe)
/// scene.add(helper)
/// ```
public final class LightProbeHelper: Mesh {
    public let lightProbe: LightProbe
    public var size: Float
    private let probeMaterial: MeshBasicMaterial

    public init(_ lightProbe: LightProbe, size: Float = 1) {
        self.lightProbe = lightProbe
        self.size = size
        let basicMaterial = MeshBasicMaterial()
        basicMaterial.vertexColors = true
        probeMaterial = basicMaterial
        super.init()
        geometry = SphereGeometry(1, 32, 16)
        material = basicMaterial
        type = "LightProbeHelper"
        onBeforeRender()
    }

    public required init() {
        fatalError("Use init(_:size:)")
    }

    public func onBeforeRender() {
        position.copy(lightProbe.position)
        scale.set(size, size, size)
        guard let normals = geometry.getAttribute(.normal, as: BufferAttribute.self) else { return }
        var colors: [Float] = []
        colors.reserveCapacity(normals.count * 3)
        let coefficients = lightProbe.sh.coefficients
        let intensity = lightProbe.intensity
        let reciprocalPi: Float = 0.318309886
        for index in 0..<normals.count {
            var normal = Vector3(normals.getX(index), normals.getY(index), normals.getZ(index))
            normal.normalize()
            let x = normal.x
            let y = normal.y
            let z = normal.z
            func coefficient(_ i: Int) -> Vector3 {
                i < coefficients.count ? coefficients[i] : Vector3()
            }
            func add(_ c: Vector3, _ scale: Float) {
                irradiance.x += c.x * scale
                irradiance.y += c.y * scale
                irradiance.z += c.z * scale
            }
            var irradiance = Vector3()
            add(coefficient(0), 0.886227)
            add(coefficient(1), 2.0 * 0.511664 * y)
            add(coefficient(2), 2.0 * 0.511664 * z)
            add(coefficient(3), 2.0 * 0.511664 * x)
            add(coefficient(4), 2.0 * 0.429043 * x * y)
            add(coefficient(5), 2.0 * 0.429043 * y * z)
            add(coefficient(6), 0.743125 * z * z - 0.247708)
            add(coefficient(7), 2.0 * 0.429043 * x * z)
            add(coefficient(8), 0.429043 * (x * x - y * y))
            let factor = reciprocalPi * intensity
            colors.append(Swift.max(0, irradiance.x * factor))
            colors.append(Swift.max(0, irradiance.y * factor))
            colors.append(Swift.max(0, irradiance.z * factor))
        }
        geometry.setAttribute(.color, Float32BufferAttribute(colors, 3))
    }

    public override func dispose() {
        geometry.dispose()
        probeMaterial.dispose()
    }
}
