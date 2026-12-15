import Dispatch
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

/// A brush-based mesh sculptor with programmatic ray and pointer strokes.
///
/// ```js
/// const sculptor = new Sculptor( mesh, camera );
/// sculptor.connect( canvas );
/// ```
///
/// ```swift
/// let sculptor = Sculptor(mesh: mesh, camera: camera)
/// sculptor.setViewportRect(viewport)
/// ```
public final class Sculptor: EventDispatcher {
    private struct ToolSettings: Sendable {
        var size: Float
        var strength: Float
        var negative: Bool
    }

    private static let defaults: [String: ToolSettings] = [
        "clay": ToolSettings(size: 50, strength: 0.5, negative: false),
        "brush": ToolSettings(size: 50, strength: 0.5, negative: false),
        "inflate": ToolSettings(size: 50, strength: 0.3, negative: false),
        "smooth": ToolSettings(size: 50, strength: 0.75, negative: false),
        "flatten": ToolSettings(size: 50, strength: 0.75, negative: true),
        "pinch": ToolSettings(size: 50, strength: 0.75, negative: false),
        "crease": ToolSettings(size: 25, strength: 0.75, negative: true),
        "drag": ToolSettings(size: 150, strength: 0.5, negative: false),
        "scale": ToolSettings(size: 50, strength: 0.5, negative: false),
    ]
    private static let clayOffsetRatio: Float = 0.1
    private static let stampSpacingRatio: Float = 0.15
    private static let topologyHysteresis2: Float = 2.05 * 2.05
    private static let maxFloat32: Float = 3.4028234663852886e38
    private static let uniformScaleTolerance: Float = 1e-10

    /// The mesh being sculpted.
    public let mesh: Mesh
    /// The camera used for pointer picking.
    public let camera: Camera
    /// The native view or object connected for pointer input.
    public var domElement: AnyObject?
    /// Whether pointer input is enabled.
    public var enabled = true

    private var toolSettings: [String: ToolSettings] = defaults
    private var tool = "clay"
    private var size: Float = 50
    private var strength: Float = 0.5
    private var negative = false
    private var detail: Float = 0.75
    private let sculptMesh = SculptorMesh()
    private var sculpting = false
    private var activePointerId: Int?
    private var lastPointerX: Float = 0
    private var lastPointerY: Float = 0
    private var hitFace = -1
    private var hitPoint = Vector3()
    private var hitNormal = Vector3()
    private var rayOrigin = Vector3()
    private var rayDirection = Vector3(0, 0, -1)
    private var localRadius2: Float = 0
    private var worldRadius2: Float = 0
    private var dragDirection = Vector3()
    private var viewportRect = Rect2(x: 0, y: 0, width: 1, height: 1)
    private var inverseMatrix = Matrix4()
    private var cachedScale2: Float = 1

    /// Creates a sculptor for a mesh and camera.
    public init(mesh: Mesh, camera: Camera) {
        precondition(mesh.materialArray == nil, "Sculptor: Multi-material meshes are not supported.")
        self.mesh = mesh
        self.camera = camera
        super.init()
        sculptMesh.initFromGeometry(mesh.geometry)
        let prepared = BufferGeometry()
        prepared.name = mesh.geometry.name
        prepared.userData = mesh.geometry.userData
        mesh.geometry = prepared
        syncGeometry()
        computeExactBounds()
    }

    /// Connects a platform view and captures its bounds for pointer input.
    public func connect(_ element: AnyObject) {
        if domElement != nil { disconnect() }
        domElement = element
        #if os(macOS)
            if let view = element as? NSView {
                let nsView = view
                nonisolated(unsafe) var bounds = Rect2(x: 0, y: 0, width: 1, height: 1)
                performOnMain {
                    bounds = Rect2(
                        x: Float(nsView.bounds.origin.x),
                        y: Float(nsView.bounds.origin.y),
                        width: Float(nsView.bounds.width),
                        height: Float(nsView.bounds.height),
                    )
                }
                viewportRect = bounds
            }
        #elseif os(iOS)
            if let view = element as? UIView {
                nonisolated(unsafe) let uiView = view
                nonisolated(unsafe) var bounds = Rect2(x: 0, y: 0, width: 1, height: 1)
                performOnMain {
                    bounds = Rect2(
                        x: Float(uiView.bounds.origin.x),
                        y: Float(uiView.bounds.origin.y),
                        width: Float(uiView.bounds.width),
                        height: Float(uiView.bounds.height),
                    )
                }
                viewportRect = bounds
            }
        #endif
        cachedScale2 = 1
    }

    private func performOnMain(_ body: @MainActor () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated(body)
        } else {
            DispatchQueue.main.sync {
                MainActor.assumeIsolated(body)
            }
        }
    }

    /// Sets the viewport rectangle used for pointer coordinates.
    public func setViewportRect(_ rect: Rect2) {
        viewportRect = rect
    }

    /// Disconnects pointer input and ends any active stroke.
    public func disconnect() {
        endStroke()
        domElement = nil
        clearHit()
    }

    /// Releases the sculptor without disposing the mesh.
    public func dispose() {
        disconnect()
    }

    /// Begins a stroke and dispatches `start`.
    @discardableResult
    public func beginStroke() -> Sculptor {
        if sculpting { return self }
        sculpting = true
        dispatchEvent(Event("start"))
        return self
    }

    /// Ends a stroke, updates exact bounds, and dispatches `end`.
    @discardableResult
    public func endStroke() -> Sculptor {
        if !sculpting { return self }
        activePointerId = nil
        sculpting = false
        sculptMesh.balanceOctree()
        computeExactBounds()
        dispatchEvent(Event("end"))
        return self
    }

    /// Applies a ray stamp and starts a stroke on a hit.
    public func strokeFromRay(_ ray: Ray, worldRadius: Float) -> Bool {
        if activePointerId != nil { return false }
        let currentTool = tool
        precondition(
            currentTool != "drag" && currentTool != "scale",
            "Sculptor: Drag and Scale require pointer input.",
        )
        guard pickFromRay(ray, worldRadius: worldRadius) else { return false }
        beginStroke()
        if !sculpting { return false }
        applyStroke()
        syncGeometry()
        return true
    }

    /// Updates the current hit from a world-space ray without sculpting.
    public func pickFromRay(_ ray: Ray, worldRadius: Float) -> Bool {
        precondition(worldRadius > 0 && worldRadius.isFinite, "Sculptor: worldRadius must be positive.")
        let directionLengthSq = ray.direction.lengthSq()
        precondition(
            ray.direction.x.isFinite && ray.direction.y.isFinite && ray.direction.z.isFinite && directionLengthSq > 0,
            "Sculptor: direction must be finite and non-zero.",
        )
        let scale2 = updateMeshMatrix()
        let worldR2 = worldRadius * worldRadius
        let localR = worldRadius / Foundation.sqrt(scale2)
        let localR2 = localR * localR
        precondition(
            localR2 > 0 && localR <= Self.maxFloat32,
            "Sculptor: worldRadius is out of range for the mesh scale.",
        )
        rayOrigin.copy(ray.origin)
        rayOrigin.applyMatrix4(inverseMatrix)
        rayDirection.copy(ray.direction)
        rayDirection.transformDirection(inverseMatrix)
        rayDirection.normalize()
        guard pickClosestFace() else {
            clearHit()
            return false
        }
        worldRadius2 = worldR2
        localRadius2 = localR2
        _ = computePickedNormal()
        return true
    }

    /// Updates the current hit from client coordinates without sculpting.
    public func pickFromPointer(_ clientX: Float, _ clientY: Float) -> Bool {
        guard intersectionRayMesh(clientX, clientY) else { return false }
        _ = computePickedNormal()
        return true
    }

    /// Applies a pointer down event for native pointer coordinates.
    public func pointerDown(_ x: Float, _ y: Float, button: Int = 0, pointerId: Int = 0) {
        guard enabled, button == 0, !sculpting else { return }
        guard intersectionRayMesh(x, y) else { return }
        _ = computePickedNormal()
        activePointerId = pointerId
        lastPointerX = x
        lastPointerY = y
        beginStroke()
    }

    /// Applies a pointer move event for native pointer coordinates.
    public func pointerMove(_ x: Float, _ y: Float, pointerId: Int = 0) {
        guard enabled, sculpting, pointerId == activePointerId else { return }
        if tool == "drag" {
            _ = sculptStrokeDrag(x, y)
        } else if tool == "scale" {
            _ = sculptStrokeScale(x, y)
        } else {
            let sampled = sculptStroke(x, y)
            if !sampled && intersectionRayMesh(x, y) { _ = computePickedNormal() }
        }
    }

    /// Applies a pointer up event for native pointer coordinates.
    public func pointerUp(_ x: Float = 0, _ y: Float = 0, pointerId: Int = 0) {
        if pointerId == activePointerId { endStroke() }
    }

    /// Returns the active tool name.
    public func getTool() -> String { tool }

    /// Selects a tool and restores its saved settings.
    @discardableResult
    public func setTool(_ value: String) -> Sculptor {
        guard let defaultSettings = Self.defaults[value] else { return self }
        if value == tool { return self }
        let settings = toolSettings[value] ?? defaultSettings
        tool = value
        size = settings.size
        strength = settings.strength
        negative = settings.negative
        return self
    }

    public func getSize() -> Float { size }

    @discardableResult
    public func setSize(_ value: Float) -> Sculptor {
        precondition(value >= 5 && value <= 500, "Sculptor: size must be between 5 and 500.")
        size = value
        toolSettings[tool]?.size = value
        return self
    }

    public func getStrength() -> Float { strength }

    @discardableResult
    public func setStrength(_ value: Float) -> Sculptor {
        precondition(value >= 0 && value <= 1, "Sculptor: strength must be between 0 and 1.")
        strength = value
        toolSettings[tool]?.strength = value
        return self
    }

    public func getNegative() -> Bool { negative }

    @discardableResult
    public func setNegative(_ value: Bool) -> Sculptor {
        negative = value
        toolSettings[tool]?.negative = value
        return self
    }

    public func getDetail() -> Float { detail }

    @discardableResult
    public func setDetail(_ value: Float) -> Sculptor {
        precondition(value >= 0 && value <= 1, "Sculptor: detail must be between 0 and 1.")
        detail = value
        return self
    }

    public func isSculpting() -> Bool { sculpting }
    public func hasHit() -> Bool { hitFace >= 0 }

    public func getHitPoint(_ target: inout Vector3) -> Vector3 {
        target.copy(hitPoint)
        return target
    }

    public func getHitNormal(_ target: inout Vector3) -> Vector3 {
        target.copy(hitNormal)
        return target
    }

    public func getWorldRadius() -> Float { Foundation.sqrt(worldRadius2) }

    /// Returns a geometry copy containing the active sculpted mesh data.
    public func getGeometry() -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.name = mesh.geometry.name
        let vertexCount = sculptMesh.getNbVertices()
        let triangleCount = sculptMesh.getNbTriangles()
        geometry.setAttribute(
            .position,
            Float32BufferAttribute(Array(sculptMesh.vertices.prefix(vertexCount * 3)), 3),
        )
        geometry.setAttribute(
            .normal,
            Float32BufferAttribute(Array(sculptMesh.renderNormals.prefix(vertexCount * 3)), 3),
        )
        geometry.setIndex(Array(sculptMesh.triangles.prefix(triangleCount * 3)))
        return geometry
    }

    private func updateMeshMatrix() -> Float {
        mesh.updateWorldMatrix(true, false)
        let e = mesh.matrixWorld.elements
        let sx2 = e[0] * e[0] + e[1] * e[1] + e[2] * e[2]
        let sy2 = e[4] * e[4] + e[5] * e[5] + e[6] * e[6]
        let sz2 = e[8] * e[8] + e[9] * e[9] + e[10] * e[10]
        let scaleMax2 = Swift.max(sx2, Swift.max(sy2, sz2))
        let scaleMin2 = Swift.min(sx2, Swift.min(sy2, sz2))
        let tolerance = scaleMax2 * Self.uniformScaleTolerance
        let dotXY = e[0] * e[4] + e[1] * e[5] + e[2] * e[6]
        let dotXZ = e[0] * e[8] + e[1] * e[9] + e[2] * e[10]
        let dotYZ = e[4] * e[8] + e[5] * e[9] + e[6] * e[10]
        precondition(
            scaleMin2.isFinite && scaleMax2.isFinite && dotXY.isFinite && dotXZ.isFinite && dotYZ.isFinite
                && scaleMin2 > Float.ulpOfOne && scaleMax2 - scaleMin2 <= tolerance
                && Swift.abs(dotXY) <= tolerance && Swift.abs(dotXZ) <= tolerance && Swift.abs(dotYZ) <= tolerance,
            "Sculptor: The mesh must have a non-zero uniform world scale without shear.",
        )
        inverseMatrix.copy(mesh.matrixWorld)
        inverseMatrix.invert()
        return (sx2 + sy2 + sz2) / 3
    }

    private func updatePointerRay(_ clientX: Float, _ clientY: Float) -> Bool {
        let nearDepth: Float = camera.reversedDepth ? 1 : -1
        let farDepth: Float = camera.reversedDepth ? 0 : 1
        let directionDepth = nearDepth + (farDepth - nearDepth) * 0.1
        let nearWorld = unproject(clientX, clientY, nearDepth)
        let farWorld = unproject(clientX, clientY, directionDepth)
        var nearLocal = nearWorld
        nearLocal.applyMatrix4(inverseMatrix)
        var farLocal = farWorld
        farLocal.applyMatrix4(inverseMatrix)
        rayOrigin.copy(nearLocal)
        var direction = Vector3()
        direction.subVectors(farLocal, nearLocal)
        let length = direction.length()
        if length == 0 || !length.isFinite { return false }
        direction.divideScalar(length)
        rayDirection.copy(direction)
        return true
    }

    private func unproject(_ clientX: Float, _ clientY: Float, _ z: Float) -> Vector3 {
        let width = Swift.max(viewportRect.width, 1)
        let height = Swift.max(viewportRect.height, 1)
        let x = ((clientX - viewportRect.minX) / width) * 2 - 1
        let y = -((clientY - viewportRect.minY) / height) * 2 + 1
        var point = Vector3(x, y, z)
        point.unproject(camera)
        return point
    }

    private func project(_ point: Vector3) -> Vector3 {
        var target = point
        target.project(camera)
        let width = Swift.max(viewportRect.width, 1)
        let height = Swift.max(viewportRect.height, 1)
        target.x = (target.x * 0.5 + 0.5) * width + viewportRect.minX
        target.y = (-target.y * 0.5 + 0.5) * height + viewportRect.minY
        return target
    }

    private func intersectionRayMesh(_ clientX: Float, _ clientY: Float, scale2: Float? = nil) -> Bool {
        let width = viewportRect.width
        let height = viewportRect.height
        if !clientX.isFinite || !clientY.isFinite || !width.isFinite || !height.isFinite || width <= 0 || height <= 0 {
            clearHit()
            return false
        }
        let scale = scale2 ?? updatePickingMatrices()
        guard updatePointerRay(clientX, clientY) else {
            clearHit()
            return false
        }
        guard pickClosestFace() else {
            clearHit()
            return false
        }
        updateRadii(scale)
        return true
    }

    private func updatePickingMatrices() -> Float {
        let scale2 = updateMeshMatrix()
        camera.updateWorldMatrix(true, false)
        return scale2
    }

    private func clearHit() {
        hitFace = -1
        localRadius2 = 0
        worldRadius2 = 0
        hitPoint.set(0, 0, 0)
        hitNormal.set(0, 0, 0)
    }

    private func pickClosestFace() -> Bool {
        hitFace = -1
        let candidates = sculptMesh.intersectRay(rayOrigin, rayDirection)
        let vertices = sculptMesh.getVertices()
        let faces = sculptMesh.getFaces()
        var distance: Float = .greatestFiniteMagnitude
        for faceIndex in candidates {
            let faceOffset = faceIndex * 4
            guard faceOffset + 2 < faces.count else { continue }
            let o1 = faces[faceOffset] * 3
            let o2 = faces[faceOffset + 1] * 3
            let o3 = faces[faceOffset + 2] * 3
            guard o1 + 2 < vertices.count, o2 + 2 < vertices.count, o3 + 2 < vertices.count else { continue }
            let v1 = Vector3(vertices[o1], vertices[o1 + 1], vertices[o1 + 2])
            let v2 = Vector3(vertices[o2], vertices[o2 + 1], vertices[o2 + 2])
            let v3 = Vector3(vertices[o3], vertices[o3 + 1], vertices[o3 + 2])
            var hit = Vector3()
            let d = SculptorUtils.intersectionRayTriangle(rayOrigin, rayDirection, v1, v2, v3, &hit)
            if d >= 0 && d < distance {
                distance = d
                hitPoint.copy(hit)
                hitFace = faceIndex
            }
        }
        return hitFace != -1
    }

    private func updateRadii(_ scale2: Float) {
        var worldPoint = hitPoint
        worldPoint.applyMatrix4(mesh.matrixWorld)
        let screen = project(worldPoint)
        var worldRadiusPoint = unproject(screen.x + size, screen.y, screen.z)
        worldRadius2 = worldPoint.distanceToSquared(worldRadiusPoint)
        localRadius2 = worldRadius2 / scale2
        worldRadiusPoint.set(0, 0, 0)
    }

    private func computePickedNormal() -> Bool {
        guard hitFace >= 0 else { return false }
        let faces = sculptMesh.getFaces()
        let vertices = sculptMesh.getVertices()
        let normals = sculptMesh.getNormals()
        let faceOffset = hitFace * 4
        guard faceOffset + 2 < faces.count else { return false }
        let o1 = faces[faceOffset] * 3
        let o2 = faces[faceOffset + 1] * 3
        let o3 = faces[faceOffset + 2] * 3
        guard o1 + 2 < vertices.count, o2 + 2 < vertices.count, o3 + 2 < vertices.count,
            o1 + 2 < normals.count, o2 + 2 < normals.count, o3 + 2 < normals.count
        else { return false }
        let d1 = hitPoint.distanceTo(Vector3(vertices[o1], vertices[o1 + 1], vertices[o1 + 2]))
        let d2 = hitPoint.distanceTo(Vector3(vertices[o2], vertices[o2 + 1], vertices[o2 + 2]))
        let d3 = hitPoint.distanceTo(Vector3(vertices[o3], vertices[o3 + 1], vertices[o3 + 2]))
        if d1 == 0 || d2 == 0 || d3 == 0 {
            let o = d1 == 0 ? o1 : (d2 == 0 ? o2 : o3)
            hitNormal.set(normals[o], normals[o + 1], normals[o + 2])
        } else {
            let w1 = 1 / d1
            let w2 = 1 / d2
            let w3 = 1 / d3
            let inv = 1 / (w1 + w2 + w3)
            hitNormal.set(
                (normals[o1] * w1 + normals[o2] * w2 + normals[o3] * w3) * inv,
                (normals[o1 + 1] * w1 + normals[o2 + 1] * w2 + normals[o3 + 1] * w3) * inv,
                (normals[o1 + 2] * w1 + normals[o2 + 2] * w2 + normals[o3 + 2] * w3) * inv,
            )
        }
        if hitNormal.length() > 0 { hitNormal.normalize() }
        return true
    }

    private func pickVerticesInSphere(_ radius2: Float) -> [Int] {
        let vertices = sculptMesh.getVertices()
        let faces = sculptMesh.intersectSphere(hitPoint, radius2, collectLeaves: true)
        let candidates = sculptMesh.getVerticesFromFaces(faces)
        let flag = sculptMesh.nextSculptFlag()
        var result: [Int] = []
        for vertex in candidates {
            let o = vertex * 3
            guard o + 2 < vertices.count else { continue }
            let dx = hitPoint.x - vertices[o]
            let dy = hitPoint.y - vertices[o + 1]
            let dz = hitPoint.z - vertices[o + 2]
            if dx * dx + dy * dy + dz * dz < radius2 {
                sculptMesh.verticesSculptFlags[vertex] = flag
                result.append(vertex)
            }
        }
        return result
    }

    private func dynamicTopology(_ pickedVertices: [Int]) -> [Int] {
        let currentDetail = detail
        if currentDetail == 0 { return pickedVertices }
        let originalPicked = pickedVertices
        let topologyVersion = sculptMesh.getTopologyVersion()
        var picked = pickedVertices
        if picked.isEmpty, hitFace >= 0 {
            picked = sculptMesh.getVerticesFromFaces([hitFace])
        }
        var faces = sculptMesh.getFacesFromVertices(picked)
        let radius2 = localRadius2
        let edgeMax2 = radius2 * (1.1 - currentDetail) * 0.2
        let edgeMin2 = edgeMax2 / Self.topologyHysteresis2
        faces = SculptorTools.subdivisionPass(sculptMesh, faces, center: hitPoint, radius2: radius2, detail2: edgeMax2)
        faces = SculptorTools.decimationPass(sculptMesh, faces, center: hitPoint, radius2: radius2, detail2: edgeMin2)
        if sculptMesh.getTopologyVersion() == topologyVersion { return originalPicked }

        var affectedVertices = sculptMesh.getVerticesFromFaces(faces)
        faces = sculptMesh.getFacesFromVertices(affectedVertices)
        affectedVertices = sculptMesh.getVerticesFromFaces(faces)
        let sculptFlags = sculptMesh.getVerticesSculptFlags()
        let sculptFlag = sculptMesh.getSculptFlag()
        var result: [Int] = []
        for vertexIndex in affectedVertices
        where vertexIndex < sculptFlags.count && sculptFlags[vertexIndex] == sculptFlag {
            result.append(vertexIndex)
        }
        sculptMesh.updateTopology(faces, affectedVertices)
        sculptMesh.updateGeometry(faces, affectedVertices)
        return result
    }

    private func applyStroke(scaleDelta: Float = 0) {
        let currentTool = tool
        let deforms = strength != 0 || currentTool == "drag" || currentTool == "scale"
        let remeshes = currentTool != "smooth" && detail != 0
        if !deforms && !remeshes { return }
        let radius2 = localRadius2
        var picked = pickVerticesInSphere(radius2)
        if remeshes { picked = dynamicTopology(picked) }
        if !deforms || picked.isEmpty { return }
        switch currentTool {
        case "clay", "flatten":
            let front = SculptorTools.getFrontVertices(sculptMesh, picked, rayDirection)
            guard let planeNormal = SculptorTools.areaNormal(sculptMesh, front) else { return }
            var planePoint = SculptorTools.areaCenter(sculptMesh, front)
            if currentTool == "clay" {
                let offset = Foundation.sqrt(radius2) * Self.clayOffsetRatio * (negative ? -1 : 1)
                planePoint.x += planeNormal.x * offset
                planePoint.y += planeNormal.y * offset
                planePoint.z += planeNormal.z * offset
            }
            SculptorTools.toolFlatten(
                sculptMesh,
                picked,
                aNormal: planeNormal,
                aCenter2: planePoint,
                center: hitPoint,
                radiusSq: radius2,
                strength: strength,
                negative: negative,
            )
        case "brush":
            SculptorTools.toolBrush(
                sculptMesh,
                picked,
                aNormal: hitNormal,
                center: hitPoint,
                radiusSq: radius2,
                strength: strength,
                negative: negative,
            )
        case "inflate":
            SculptorTools.toolInflate(
                sculptMesh,
                picked,
                center: hitPoint,
                radiusSq: radius2,
                strength: strength,
                negative: negative,
            )
        case "smooth":
            SculptorTools.toolSmooth(sculptMesh, picked, strength: strength)
        case "pinch":
            SculptorTools.toolPinch(
                sculptMesh,
                picked,
                center: hitPoint,
                radiusSq: radius2,
                strength: strength,
                negative: negative,
            )
        case "crease":
            SculptorTools.toolCrease(
                sculptMesh,
                picked,
                aNormal: hitNormal,
                center: hitPoint,
                radiusSq: radius2,
                strength: strength,
                negative: negative,
            )
        case "drag":
            SculptorTools.toolDrag(sculptMesh, picked, center: hitPoint, radiusSq: radius2, dragDir: dragDirection)
        case "scale":
            SculptorTools.toolScale(sculptMesh, picked, center: hitPoint, radiusSq: radius2, deltaScale: scaleDelta)
        default:
            break
        }
        let faces = sculptMesh.getFacesFromVertices(picked)
        let affected = sculptMesh.getVerticesFromFaces(faces)
        sculptMesh.updateGeometry(faces, affected)
        boundsDirty = true
    }

    private var boundsDirty = false

    private func sculptStroke(_ clientX: Float, _ clientY: Float) -> Bool {
        let dx = clientX - lastPointerX
        let dy = clientY - lastPointerY
        let distance = hypot(dx, dy)
        let minSpacing = Self.stampSpacingRatio * size
        if distance <= minSpacing { return false }
        let count = Swift.max(1, Int(distance / minSpacing))
        let stepX = dx / Float(count)
        let stepY = dy / Float(count)
        var x = lastPointerX + stepX
        var y = lastPointerY + stepY
        var stamped = false
        var pointerSampled = false
        let scale2 = updatePickingMatrices()
        for i in 0..<count {
            pointerSampled = i == count - 1
            guard intersectionRayMesh(x, y, scale2: scale2) else { break }
            _ = computePickedNormal()
            applyStroke()
            stamped = true
            x += stepX
            y += stepY
        }
        lastPointerX = clientX
        lastPointerY = clientY
        if stamped { syncGeometry() }
        return pointerSampled
    }

    private func updateDragDirection(_ clientX: Float, _ clientY: Float, _ scale2: Float) -> Bool {
        guard updatePointerRay(clientX, clientY) else { return false }
        let abx = rayDirection.x
        let aby = rayDirection.y
        let abz = rayDirection.z
        let px = hitPoint.x - rayOrigin.x
        let py = hitPoint.y - rayOrigin.y
        let pz = hitPoint.z - rayOrigin.z
        let denominator = abx * abx + aby * aby + abz * abz
        let projection = denominator > 0 ? (abx * px + aby * py + abz * pz) / denominator : 0
        let x = rayOrigin.x + abx * projection
        let y = rayOrigin.y + aby * projection
        let z = rayOrigin.z + abz * projection
        dragDirection.set(x - hitPoint.x, y - hitPoint.y, z - hitPoint.z)
        hitPoint.set(x, y, z)
        updateRadii(scale2)
        return true
    }

    private func sculptStrokeDrag(_ clientX: Float, _ clientY: Float) -> Bool {
        let dx = clientX - lastPointerX
        let dy = clientY - lastPointerY
        let distance = hypot(dx, dy)
        if distance == 0 { return false }
        let count = Swift.max(1, Int(distance / (Self.stampSpacingRatio * size)))
        let stepX = dx / Float(count)
        let stepY = dy / Float(count)
        var x = lastPointerX + stepX
        var y = lastPointerY + stepY
        var stamped = false
        let scale2 = updatePickingMatrices()
        for _ in 0..<count {
            guard updateDragDirection(x, y, scale2) else { break }
            _ = computePickedNormal()
            applyStroke()
            stamped = true
            x += stepX
            y += stepY
        }
        lastPointerX = clientX
        lastPointerY = clientY
        if stamped { syncGeometry() }
        return stamped
    }

    private func sculptStrokeScale(_ clientX: Float, _ clientY: Float) -> Bool {
        let scaleDelta = clientX - lastPointerX
        lastPointerX = clientX
        lastPointerY = clientY
        if scaleDelta == 0 { return false }
        applyStroke(scaleDelta: scaleDelta)
        syncGeometry()
        return true
    }

    private func syncGeometry() {
        let geometry = mesh.geometry
        let vertexCount = sculptMesh.getNbVertices()
        let positions = Array(sculptMesh.getVertices().prefix(vertexCount * 3))
        let normals = Array(sculptMesh.getRenderNormals().prefix(vertexCount * 3))
        let indices = Array(sculptMesh.getTriangles().prefix(sculptMesh.getNbTriangles() * 3))
        geometry.setAttribute(.position, Float32BufferAttribute(positions, 3))
        geometry.setAttribute(.normal, Float32BufferAttribute(normals, 3))
        geometry.setIndex(indices)
        geometry.setDrawRange(0, Float(indices.count))
        boundsDirty = true
        dispatchEvent(Event("change"))
    }

    private func computeExactBounds() {
        let geometry = mesh.geometry
        let vertices = sculptMesh.getVertices()
        let length = sculptMesh.getNbVertices() * 3
        if geometry.boundingBox == nil { geometry.boundingBox = Box3() }
        if geometry.boundingSphere == nil { geometry.boundingSphere = Sphere() }
        geometry.boundingBox?.makeEmpty()
        var i = 0
        while i < length && i + 2 < vertices.count {
            geometry.boundingBox?.expandByPoint(Vector3(vertices[i], vertices[i + 1], vertices[i + 2]))
            i += 3
        }
        if let box = geometry.boundingBox {
            var center = Vector3()
            box.getCenter(&center)
            geometry.boundingSphere?.center = center
        }
        var radius2: Float = 0
        i = 0
        while i < length && i + 2 < vertices.count {
            let p = Vector3(vertices[i], vertices[i + 1], vertices[i + 2])
            if let sphere = geometry.boundingSphere {
                radius2 = Swift.max(radius2, sphere.center.distanceToSquared(p))
            }
            i += 3
        }
        geometry.boundingSphere?.radius = Foundation.sqrt(radius2)
        boundsDirty = false
    }
}
