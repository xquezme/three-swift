import AppKit

@MainActor
enum DemoAppIcon {
    static func image() -> NSImage? {
        for bundle in [Bundle.main, Bundle.module] {
            if let url =
                bundle.url(forResource: "AppIcon", withExtension: "icns")
                ?? bundle.url(forResource: "AppIcon", withExtension: "png"),
                let image = NSImage(contentsOf: url)
            {
                image.size = NSSize(width: 512, height: 512)
                return image
            }
        }
        return nil
    }
}
