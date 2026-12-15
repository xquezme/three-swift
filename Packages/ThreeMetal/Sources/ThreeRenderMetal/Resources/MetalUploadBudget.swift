import Foundation

/// Tracks GPU upload bytes for one render frame and enforces an optional byte budget.
///
/// A zero limit allows every upload. When a limit is positive, the first upload always runs so
/// large assets make progress, and later uploads wait for a later frame after the budget resets.
final class MetalUploadBudget {
    private var frameID: UInt64 = .max
    private var usedBytes = 0

    /// The maximum upload bytes per frame. Zero allows every upload.
    var limit = 0

    /// The bytes accepted in the current frame.
    var used: Int { usedBytes }

    /// Resets the byte counter for a new frame.
    func beginFrame(_ frameID: UInt64) {
        guard self.frameID != frameID else { return }
        self.frameID = frameID
        usedBytes = 0
    }

    /// Reserves upload bytes and returns whether the upload can proceed this frame.
    ///
    /// - Parameters:
    ///   - bytes: The number of bytes the upload needs.
    ///   - urgent: Whether the upload must run in the current frame.
    /// - Returns: `true` when the upload is allowed.
    func request(_ bytes: Int, urgent: Bool = false) -> Bool {
        guard bytes > 0 else { return true }
        guard limit > 0, !urgent else {
            usedBytes += Swift.max(0, bytes)
            return true
        }
        if usedBytes > 0, usedBytes + bytes > limit {
            return false
        }
        usedBytes += bytes
        return true
    }
}
