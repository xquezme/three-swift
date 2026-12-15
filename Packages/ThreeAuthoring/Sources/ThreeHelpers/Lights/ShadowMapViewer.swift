import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Displays a shadow map as a screen-space HUD panel.
///
/// ```js
/// const viewer = new ShadowMapViewer( light );
/// viewer.update();
/// ```
///
/// ```swift
/// let viewer = ShadowMapViewer(light: light)
/// viewer.update(viewportWidth: 1024, viewportHeight: 768)
/// ```
public final class ShadowMapViewer {
    public let light: Light
    public var enabled = true
    public var size = SIMD2<Float>(width: 256, height: 256)
    public var position = MetalPoint(x: 10, y: 10)
    public let scene = Scene()
    public let camera: OrthographicCamera
    public let mesh: Mesh
    public let material: ShaderMaterial
    public var viewportWidth: Float
    public var viewportHeight: Float

    public init(light: Light, viewportWidth: Float = 1024, viewportHeight: Float = 768) {
        self.light = light
        self.viewportWidth = viewportWidth
        self.viewportHeight = viewportHeight
        camera = OrthographicCamera(
            Float(-viewportWidth / 2),
            Float(viewportWidth / 2),
            Float(viewportHeight / 2),
            Float(-viewportHeight / 2),
            1,
            10,
        )
        camera.position.set(0, 0, 2)
        material = ShaderMaterial(
            parameters: .init(
                name: "ShadowMapViewer",
                uniforms: [
                    "tDiffuse": Uniform(Texture()),
                    "opacity": Uniform(Float(1)),
                    "reversedDepth": Uniform(Float(0)),
                ],
                vertexShader: Self.vertexShader,
                fragmentShader: Self.fragmentShader,
            )
        )
        let geometry = PlaneGeometry(Float(size.width), Float(size.height))
        mesh = Mesh(geometry, material)
        scene.add(mesh)
        update()
    }

    public func setSize(width: Float, height: Float) {
        size = SIMD2<Float>(width: width, height: height)
        mesh.scale.set(Float(width) / 256, Float(height) / 256, 1)
        update()
    }

    public func setPosition(x: Float, y: Float) {
        position = MetalPoint(x: x, y: y)
        update()
    }

    public func update() {
        let width = Float(size.width)
        let height = Float(size.height)
        mesh.scale.set(width / 256, height / 256, 1)
        mesh.position.set(
            Float(-viewportWidth / 2) + width / 2 + Float(position.x),
            Float(viewportHeight / 2) - height / 2 - Float(position.y),
            0,
        )
        camera.left = Float(-viewportWidth / 2)
        camera.right = Float(viewportWidth / 2)
        camera.top = Float(viewportHeight / 2)
        camera.bottom = Float(-viewportHeight / 2)
        camera.updateProjectionMatrix()
        mesh.updateMatrixWorld(true)
    }

    public func updateForWindowResize(width: Float, height: Float) {
        viewportWidth = width
        viewportHeight = height
        update()
    }

    public func render(_ renderer: MetalRenderer) {
        guard enabled else { return }
        let shadow: LightShadow?
        if let directional = light as? DirectionalLight {
            shadow = directional.shadow
        } else if let spot = light as? SpotLight {
            shadow = spot.shadow
        } else {
            shadow = nil
        }
        guard let texture = shadow?.map?.texture else { return }
        material.uniforms["tDiffuse"]?.value = texture
        renderer.setRenderTarget(nil)
        renderer.clear(color: false, depth: true, stencil: false)
        renderer.render(scene, camera)
    }

    private static let vertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    private static let fragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float opacity;
        uniform float reversedDepth;
        varying vec2 vUv;
        void main() {
            float depth = texture2D(tDiffuse, vUv).r;
            float value = depth;
            if (reversedDepth < 0.5) {
                value = 1.0 - depth;
            }
            gl_FragColor = vec4(vec3(value), opacity);
        }
        """
}
