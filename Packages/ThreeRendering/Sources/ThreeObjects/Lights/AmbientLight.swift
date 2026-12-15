@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

/// A light that illuminates all objects in the scene equally.
///
/// ```js
/// const light = new THREE.AmbientLight( 0x404040 );
/// scene.add( light );
/// ```
///
/// ```swift
/// let light = AmbientLight(0x404040)
/// scene.add(light)
/// ```
@ThreeFlag("isAmbientLight")
open class AmbientLight: Light {
    public required init() {
        super.init()
        type = .ambientLight
    }
}
