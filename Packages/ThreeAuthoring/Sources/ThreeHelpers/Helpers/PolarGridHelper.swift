import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMacros
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// An object to define polar grids.
///
/// ```js
/// const radius = 10;
/// const sectors = 16;
/// const rings = 8;
/// const divisions = 64;
///
/// const helper = new THREE.PolarGridHelper( radius, sectors, rings, divisions );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let radius: Float = 10
/// let sectors: Float = 16
/// let rings: Float = 8
/// let divisions: Float = 64
///
/// let helper = PolarGridHelper(radius, sectors, rings, divisions)
/// scene.add(helper)
/// ```
@ThreeFlag("isPolarGridHelper")
open class PolarGridHelper: LineSegments {
    public required init() {
        super.init()
        configure(
            radius: 10,
            sectors: 16,
            rings: 8,
            divisions: 64,
            color1: Color(0x444444),
            color2: Color(0x888888),
        )
    }

    /// Creates a polar grid helper with radius, sectors, rings, divisions, and colors.
    public convenience init(
        _ radius: Float,
        _ sectors: Float = 16,
        _ rings: Float = 8,
        _ divisions: Float = 64,
        _ color1: any MaterialColorConvertible = Color(0x444444),
        _ color2: any MaterialColorConvertible = Color(0x888888),
    ) {
        self.init()
        configure(
            radius: radius,
            sectors: sectors,
            rings: rings,
            divisions: divisions,
            color1: color1.materialColor,
            color2: color2.materialColor,
        )
    }

    private func configure(
        radius: Float,
        sectors: Float,
        rings: Float,
        divisions: Float,
        color1: Color,
        color2: Color,
    ) {
        type = "PolarGridHelper"
        var vertices: [Float] = []
        var colors: [Float] = []

        if sectors > 1 {
            let sectorCount = Int(sectors)
            for i in 0..<sectorCount {
                let v = Float(i) / Float(sectorCount) * (.pi * 2)
                let x = Foundation.sin(v) * radius
                let z = Foundation.cos(v) * radius
                vertices.append(contentsOf: [0, 0, 0, x, 0, z])

                let color = (i & 1) != 0 ? color1 : color2
                colors.append(contentsOf: [color.r, color.g, color.b])
                colors.append(contentsOf: [color.r, color.g, color.b])
            }
        }

        let ringCount = Int(rings)
        let divisionCount = Int(divisions)
        for i in 0..<ringCount {
            let color = (i & 1) != 0 ? color1 : color2
            let r = radius - (radius / rings * Float(i))
            for j in 0..<divisionCount {
                var v = Float(j) / Float(divisionCount) * (.pi * 2)
                var x = Foundation.sin(v) * r
                var z = Foundation.cos(v) * r
                vertices.append(contentsOf: [x, 0, z])
                colors.append(contentsOf: [color.r, color.g, color.b])

                v = Float(j + 1) / Float(divisionCount) * (.pi * 2)
                x = Foundation.sin(v) * r
                z = Foundation.cos(v) * r
                vertices.append(contentsOf: [x, 0, z])
                colors.append(contentsOf: [color.r, color.g, color.b])
            }
        }

        let geometry = BufferGeometry()
        geometry.setAttribute(.position, Float32BufferAttribute(vertices, 3))
        geometry.setAttribute(.color, Float32BufferAttribute(colors, 3))
        self.geometry = geometry
        material = LineBasicMaterial(parameters: .init(vertexColors: true, toneMapped: false))
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
