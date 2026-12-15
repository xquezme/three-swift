import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import simd

/// Lighting state gathered from a scene for one frame.
struct CollectedLights: Sendable {
    var uniforms: ThreeLightingUniforms
    /// Shader defines mirroring the Three.js `NUM_*_LIGHTS` program flags.
    let defines: [String: String]

    init(uniforms: ThreeLightingUniforms) {
        self.uniforms = uniforms
        defines = [
            "NUM_DIR_LIGHTS": String(Int(uniforms.counts.x)),
            "NUM_POINT_LIGHTS": String(Int(uniforms.counts.y)),
            "NUM_SPOT_LIGHTS": String(Int(uniforms.counts.z)),
            "NUM_HEMI_LIGHTS": String(Int(uniforms.counts.w)),
        ]
    }

    var directionalCount: Int { Int(uniforms.counts.x) }
    var pointCount: Int { Int(uniforms.counts.y) }
    var spotCount: Int { Int(uniforms.counts.z) }
    var hemisphereCount: Int { Int(uniforms.counts.w) }
}

/// Visible directional, point, and spot light instances matching the collected uniform slots.
struct CollectedLightSources {
    var lights: CollectedLights
    var directionalLights: [DirectionalLight]
    var pointLights: [PointLight]
    var spotLights: [SpotLight]
    var sunLights: [SunLight]
    var directionalUniforms: [ThreeDirectionalLightUniform] = []
    var pointUniforms: [ThreePointLightUniform] = []
    var spotUniforms: [ThreeSpotLightUniform] = []
    var hemisphereUniforms: [ThreeHemisphereLightUniform] = []
}

/// Traverses a scene for visible lights and packs them into fixed-size view-space uniforms.
enum LightCollector: Sendable {
    static func collect(scene: Scene, camera: Camera) -> CollectedLights {
        collectSources(scene: scene, camera: camera).lights
    }
    static func collectSources(scene: Scene, camera: Camera) -> CollectedLightSources {
        var sources = CollectedLightSources(
            lights: CollectedLights(uniforms: ThreeLightingUniforms()),
            directionalLights: [],
            pointLights: [],
            spotLights: [],
            sunLights: [],
        )
        collectSources(scene: scene, camera: camera, into: &sources)
        return sources
    }
    static func collectSources(
        scene: Scene,
        camera: Camera,
        into sources: inout CollectedLightSources,
    ) {
        sources.directionalLights.removeAll(keepingCapacity: true)
        sources.pointLights.removeAll(keepingCapacity: true)
        sources.spotLights.removeAll(keepingCapacity: true)
        sources.sunLights.removeAll(keepingCapacity: true)
        sources.directionalUniforms.removeAll(keepingCapacity: true)
        sources.pointUniforms.removeAll(keepingCapacity: true)
        sources.spotUniforms.removeAll(keepingCapacity: true)
        sources.hemisphereUniforms.removeAll(keepingCapacity: true)
        let viewMatrix = camera.matrixWorldInverse
        var ambient = SIMD3<Float>(repeating: 0)

        func visit(_ object: Object3D) {
            guard object.visible else { return }
            if object.layers.test(camera.layers) {
                if let light = object as? AmbientLight {
                    ambient += linearColor(light.color, light.intensity)
                } else if let light = object as? HemisphereLight {
                    if sources.hemisphereUniforms.count < LightLimits.hemisphere {
                        var worldPosition = Vector3()
                        light.getWorldPosition(&worldPosition)
                        var direction = worldPosition
                        direction.transformDirection(viewMatrix)
                        sources.hemisphereUniforms.append(
                            ThreeHemisphereLightUniform(
                                direction: SIMD4<Float>(
                                    Float(direction.x),
                                    Float(direction.y),
                                    Float(direction.z),
                                    0,
                                ),
                                skyColor: SIMD4<Float>(linearColor(light.color, light.intensity), 0),
                                groundColor: SIMD4<Float>(linearColor(light.groundColor, light.intensity), 0),
                            )
                        )
                    }
                } else if let light = object as? DirectionalLight {
                    if sources.directionalUniforms.count < LightLimits.directional {
                        let direction = lightDirection(
                            light: light,
                            target: light.target,
                            viewMatrix: viewMatrix,
                        )
                        sources.directionalUniforms.append(
                            ThreeDirectionalLightUniform(
                                direction: SIMD4<Float>(
                                    Float(direction.x),
                                    Float(direction.y),
                                    Float(direction.z),
                                    0,
                                ),
                                color: SIMD4<Float>(linearColor(light.color, light.intensity), 0),
                            )
                        )
                        sources.directionalLights.append(light)
                    }
                } else if let light = object as? SunLight {
                    sources.sunLights.append(light)
                } else if let light = object as? PointLight {
                    if sources.pointUniforms.count < LightLimits.point {
                        let position = viewPosition(light, viewMatrix: viewMatrix)
                        sources.pointUniforms.append(
                            ThreePointLightUniform(
                                positionDistance: SIMD4<Float>(
                                    Float(position.x),
                                    Float(position.y),
                                    Float(position.z),
                                    Float(light.distance),
                                ),
                                colorDecay: SIMD4<Float>(
                                    linearColor(light.color, light.intensity),
                                    Float(light.decay),
                                ),
                            )
                        )
                        sources.pointLights.append(light)
                    }
                } else if let light = object as? SpotLight {
                    if sources.spotUniforms.count < LightLimits.spot {
                        let position = viewPosition(light, viewMatrix: viewMatrix)
                        let direction = lightDirection(
                            light: light,
                            target: light.target,
                            viewMatrix: viewMatrix,
                        )
                        sources.spotUniforms.append(
                            ThreeSpotLightUniform(
                                positionDistance: SIMD4<Float>(
                                    Float(position.x),
                                    Float(position.y),
                                    Float(position.z),
                                    Float(light.distance),
                                ),
                                colorDecay: SIMD4<Float>(
                                    linearColor(light.color, light.intensity),
                                    Float(light.decay),
                                ),
                                directionConeCos: SIMD4<Float>(
                                    Float(direction.x),
                                    Float(direction.y),
                                    Float(direction.z),
                                    Float(Foundation.cos(light.angle)),
                                ),
                                penumbraCos: SIMD4<Float>(
                                    Float(Foundation.cos(light.angle * (1 - light.penumbra))),
                                    0,
                                    0,
                                    0,
                                ),
                            )
                        )
                        sources.spotLights.append(light)
                    }
                }
            }
            for child in object.children {
                visit(child)
            }
        }

        visit(scene)
        // LightProbe and RectAreaLight are intentionally skipped for now.

        var uniforms = ThreeLightingUniforms()
        uniforms.ambient = SIMD4<Float>(ambient, 0)
        uniforms.counts = SIMD4<UInt32>(
            UInt32(sources.directionalUniforms.count),
            UInt32(sources.pointUniforms.count),
            UInt32(sources.spotUniforms.count),
            UInt32(sources.hemisphereUniforms.count),
        )
        uniforms.setDirectional(sources.directionalUniforms)
        uniforms.setPoint(sources.pointUniforms)
        uniforms.setSpot(sources.spotUniforms)
        uniforms.setHemisphere(sources.hemisphereUniforms)
        sources.lights = CollectedLights(uniforms: uniforms)
    }
    private static func linearColor(_ color: Color, _ intensity: Float) -> SIMD3<Float> {
        SIMD3<Float>(Float(color.r), Float(color.g), Float(color.b)) * Float(intensity)
    }
    private static func viewPosition(_ light: Light, viewMatrix: Matrix4) -> Vector3 {
        var position = Vector3()
        light.getWorldPosition(&position)
        position.applyMatrix4(viewMatrix)
        return position
    }
    private static func lightDirection(light: Light, target: Object3D, viewMatrix: Matrix4) -> Vector3 {
        var worldPosition = Vector3()
        light.getWorldPosition(&worldPosition)
        var targetPosition = Vector3()
        target.getWorldPosition(&targetPosition)
        var direction = worldPosition
        direction.sub(targetPosition)
        direction.normalize()
        direction.transformDirection(viewMatrix)
        return direction
    }
}
