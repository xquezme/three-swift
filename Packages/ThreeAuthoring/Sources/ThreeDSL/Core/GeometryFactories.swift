import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeGeometries

extension BufferGeometry {
    /// Creates a box geometry with the given dimensions and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const geometry = new THREE.BoxGeometry( 1, 1, 1 );
    /// ```
    ///
    /// ```swift
    /// let geometry = BufferGeometry.box(width: 1, height: 1, depth: 1)
    /// ```
    public static func box(
        width: Float = 1,
        height: Float = 1,
        depth: Float = 1,
        widthSegments: Float = 1,
        heightSegments: Float = 1,
        depthSegments: Float = 1,
    ) -> BoxGeometry {
        BoxGeometry(width, height, depth, widthSegments, heightSegments, depthSegments)
    }

    /// Creates a box geometry from positional dimensions and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    public static func box(
        _ width: Float,
        _ height: Float,
        _ depth: Float,
        _ widthSegments: Float = 1,
        _ heightSegments: Float = 1,
        _ depthSegments: Float = 1,
    ) -> BoxGeometry {
        BoxGeometry(width, height, depth, widthSegments, heightSegments, depthSegments)
    }

    /// Creates a plane geometry with the given dimensions and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    public static func plane(
        width: Float = 1,
        height: Float = 1,
        widthSegments: Float = 1,
        heightSegments: Float = 1,
    ) -> PlaneGeometry {
        PlaneGeometry(width, height, widthSegments, heightSegments)
    }

    /// Creates a sphere geometry with the given radius and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func sphere(
        radius: Float = 1,
        widthSegments: Float = 32,
        heightSegments: Float = 16,
        phiStart: Float = 0,
        phiLength: Float = .pi * 2,
        thetaStart: Float = 0,
        thetaLength: Float = .pi,
    ) -> SphereGeometry {
        SphereGeometry(radius, widthSegments, heightSegments, phiStart, phiLength, thetaStart, thetaLength)
    }

    /// Creates a circle geometry with the given radius and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func circle(
        radius: Float = 1,
        segments: Float = 32,
        thetaStart: Float = 0,
        thetaLength: Float = .pi * 2,
    ) -> CircleGeometry {
        CircleGeometry(radius, segments, thetaStart, thetaLength)
    }

    /// Creates a ring geometry with the given radii and segment counts.
    ///
    /// Layer: `ThreeDSL`.
    public static func ring(
        innerRadius: Float = 0.5,
        outerRadius: Float = 1,
        thetaSegments: Float = 32,
        phiSegments: Float = 1,
        thetaStart: Float = 0,
        thetaLength: Float = .pi * 2,
    ) -> RingGeometry {
        RingGeometry(innerRadius, outerRadius, thetaSegments, phiSegments, thetaStart, thetaLength)
    }

    /// Creates a cylinder geometry with the given dimensions and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func cylinder(
        radiusTop: Float = 1,
        radiusBottom: Float = 1,
        height: Float = 1,
        radialSegments: Float = 32,
        heightSegments: Float = 1,
        openEnded: Bool = false,
        thetaStart: Float = 0,
        thetaLength: Float = .pi * 2,
    ) -> CylinderGeometry {
        CylinderGeometry(
            radiusTop,
            radiusBottom,
            height,
            radialSegments,
            heightSegments,
            openEnded,
            thetaStart,
            thetaLength,
        )
    }

    /// Creates a cone geometry with the given dimensions and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func cone(
        radius: Float = 1,
        height: Float = 1,
        radialSegments: Float = 32,
        heightSegments: Float = 1,
        openEnded: Bool = false,
        thetaStart: Float = 0,
        thetaLength: Float = .pi * 2,
    ) -> ConeGeometry {
        ConeGeometry(radius, height, radialSegments, heightSegments, openEnded, thetaStart, thetaLength)
    }

    /// Creates a capsule geometry with the given dimensions and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func capsule(
        radius: Float = 1,
        height: Float = 1,
        capSegments: Float = 4,
        radialSegments: Float = 8,
        heightSegments: Float = 1,
    ) -> CapsuleGeometry {
        CapsuleGeometry(radius, height, capSegments, radialSegments, heightSegments)
    }

    /// Creates a torus geometry with the given radii and segments.
    ///
    /// Layer: `ThreeDSL`.
    public static func torus(
        radius: Float = 1,
        tube: Float = 0.4,
        radialSegments: Float = 12,
        tubularSegments: Float = 48,
        arc: Float = .pi * 2,
        thetaStart: Float = 0,
        thetaLength: Float = .pi * 2,
    ) -> TorusGeometry {
        TorusGeometry(radius, tube, radialSegments, tubularSegments, arc, thetaStart, thetaLength)
    }

    /// Creates a torus knot geometry with the given radii and curve parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func torusKnot(
        radius: Float = 1,
        tube: Float = 0.4,
        tubularSegments: Float = 64,
        radialSegments: Float = 8,
        p: Float = 2,
        q: Float = 3,
    ) -> TorusKnotGeometry {
        TorusKnotGeometry(radius, tube, tubularSegments, radialSegments, p, q)
    }

    /// Creates an icosahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func icosahedron(radius: Float = 1, detail: Int = 0) -> IcosahedronGeometry {
        IcosahedronGeometry(radius, detail)
    }

    /// Creates an octahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func octahedron(radius: Float = 1, detail: Int = 0) -> OctahedronGeometry {
        OctahedronGeometry(radius, detail)
    }

    /// Creates a tetrahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func tetrahedron(radius: Float = 1, detail: Int = 0) -> TetrahedronGeometry {
        TetrahedronGeometry(radius, detail)
    }

    /// Creates a dodecahedron geometry with the given radius and detail level.
    ///
    /// Layer: `ThreeDSL`.
    public static func dodecahedron(radius: Float = 1, detail: Int = 0) -> DodecahedronGeometry {
        DodecahedronGeometry(radius, detail)
    }

    /// Creates an empty buffer geometry.
    ///
    /// Layer: `ThreeDSL`.
    public static func bufferGeometry() -> BufferGeometry {
        BufferGeometry()
    }
}
