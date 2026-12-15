@MainActor
enum TextureIDCounters {
    private static var textureID = 0
    private static var sourceID = 0

    static func nextTextureID() -> Int {
        defer { textureID += 1 }
        return textureID
    }

    static func nextSourceID() -> Int {
        defer { sourceID += 1 }
        return sourceID
    }
}
