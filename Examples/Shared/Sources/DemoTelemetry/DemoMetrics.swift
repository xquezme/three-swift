import Darwin
import Foundation
import IOKit
import Observation
import QuartzCore

enum SystemMetrics {
    /// Returns the GPU device utilization percentage reported by the accelerator driver, if available.
    static func gpuLoadPercent() -> Double? {
        guard let matching = IOServiceMatching("IOAccelerator") else { return nil }
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS else {
            return nil
        }
        defer { IOObjectRelease(iterator) }
        var best: Double?
        while true {
            let entry = IOIteratorNext(iterator)
            guard entry != 0 else { break }
            defer { IOObjectRelease(entry) }
            var properties: Unmanaged<CFMutableDictionary>?
            guard IORegistryEntryCreateCFProperties(entry, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
                let dictionary = properties?.takeRetainedValue() as? [String: Any],
                let statistics = dictionary["PerformanceStatistics"] as? [String: Any]
            else { continue }
            for key in ["Device Utilization %", "GPU Activity(%)", "Renderer Utilization %"] {
                if let number = statistics[key] as? NSNumber {
                    let value = max(0, min(100, number.doubleValue))
                    best = max(best ?? 0, value)
                    break
                }
            }
        }
        return best
    }

    static func residentMemoryBytes() -> UInt64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.stride / MemoryLayout<natural_t>.stride
        )
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { rebound in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), rebound, &count)
            }
        }
        return result == KERN_SUCCESS ? info.phys_footprint : 0
    }

    static func cpuLoadPercent(previous: inout (active: UInt64, total: UInt64)?) -> Double {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(
            MemoryLayout<host_cpu_load_info_data_t>.stride / MemoryLayout<integer_t>.stride
        )
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { rebound in
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, rebound, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        let user = UInt64(info.cpu_ticks.0)
        let system = UInt64(info.cpu_ticks.1)
        let idle = UInt64(info.cpu_ticks.2)
        let nice = UInt64(info.cpu_ticks.3)
        let active = user + system + nice
        let total = active + idle
        defer { previous = (active, total) }
        guard let previous, total > previous.total else { return 0 }
        let deltaTotal = total - previous.total
        let deltaActive = active > previous.active ? active - previous.active : 0
        return Double(deltaActive) / Double(deltaTotal) * 100
    }
}

@MainActor
@Observable
public final class DemoMetricsMonitor {
    public private(set) var fps: Double = 0
    public private(set) var gpuMilliseconds: Double = 0
    public private(set) var gpuLoadPercent: Double = 0
    public private(set) var memoryMegabytes: Double = 0
    public private(set) var cpuPercent: Double = 0

    @ObservationIgnored private var lastTimestamp: CFTimeInterval = 0
    @ObservationIgnored private var elapsed: CFTimeInterval = 0
    @ObservationIgnored private var frames = 0
    @ObservationIgnored private var previousCPU: (active: UInt64, total: UInt64)?

    public init() {}

    public func recordFrame(timestamp: CFTimeInterval, gpuSeconds: Double) {
        if lastTimestamp > 0 {
            let delta = timestamp - lastTimestamp
            if delta > 0, delta < 1 {
                elapsed += delta
                frames += 1
            }
        }
        lastTimestamp = timestamp
        gpuMilliseconds = max(0, gpuSeconds) * 1000
        if elapsed >= 0.25 {
            fps = Double(frames) / elapsed
            elapsed = 0
            frames = 0
            refreshSystemMetrics()
        }
    }

    public func refreshSystemMetrics() {
        memoryMegabytes = Double(SystemMetrics.residentMemoryBytes()) / 1_048_576
        cpuPercent = SystemMetrics.cpuLoadPercent(previous: &previousCPU)
        if let deviceLoad = SystemMetrics.gpuLoadPercent(), deviceLoad > 0.5 {
            gpuLoadPercent = deviceLoad
        } else if fps > 0.01 {
            let frameMilliseconds = 1000 / fps
            gpuLoadPercent = min(100, gpuMilliseconds / frameMilliseconds * 100)
        }
    }

    public func reset() {
        lastTimestamp = 0
        elapsed = 0
        frames = 0
        previousCPU = nil
        fps = 0
        gpuMilliseconds = 0
        gpuLoadPercent = 0
    }

    public var summary: String {
        String(
            format: "%.1f FPS · GPU %.0f%% (%.2f ms) · CPU %.0f%% · %.0f MB",
            fps,
            gpuLoadPercent,
            gpuMilliseconds,
            cpuPercent,
            memoryMegabytes,
        )
    }
}

/// Objective-C friendly sampler with the same metrics as ``DemoMetricsMonitor``.
@MainActor
@objc(DemoMetricsProbe)
public final class DemoMetricsProbe: NSObject {
    @objc public private(set) var fps: Double = 0
    @objc public private(set) var gpuMilliseconds: Double = 0
    @objc public private(set) var gpuLoadPercent: Double = 0
    @objc public private(set) var memoryMegabytes: Double = 0
    @objc public private(set) var cpuPercent: Double = 0

    private var lastTimestamp: CFTimeInterval = 0
    private var elapsed: CFTimeInterval = 0
    private var frames = 0
    private var previousCPU: (active: UInt64, total: UInt64)?

    @objc public override init() {
        super.init()
    }

    @objc(recordFrameWithTimestamp:gpuSeconds:) public func recordFrame(timestamp: Double, gpuSeconds: Double) {
        if lastTimestamp > 0 {
            let delta = timestamp - lastTimestamp
            if delta > 0, delta < 1 {
                elapsed += delta
                frames += 1
            }
        }
        lastTimestamp = timestamp
        gpuMilliseconds = max(0, gpuSeconds) * 1000
        if elapsed >= 0.25 {
            fps = Double(frames) / elapsed
            elapsed = 0
            frames = 0
            refreshSystemMetrics()
        }
    }

    @objc public func refreshSystemMetrics() {
        memoryMegabytes = Double(SystemMetrics.residentMemoryBytes()) / 1_048_576
        cpuPercent = SystemMetrics.cpuLoadPercent(previous: &previousCPU)
        if let deviceLoad = SystemMetrics.gpuLoadPercent(), deviceLoad > 0.5 {
            gpuLoadPercent = deviceLoad
        } else if fps > 0.01 {
            let frameMilliseconds = 1000 / fps
            gpuLoadPercent = min(100, gpuMilliseconds / frameMilliseconds * 100)
        }
    }

    @objc public func reset() {
        lastTimestamp = 0
        elapsed = 0
        frames = 0
        previousCPU = nil
        fps = 0
        gpuMilliseconds = 0
        gpuLoadPercent = 0
    }

    @objc public var summary: String {
        String(
            format: "%.1f FPS · GPU %.0f%% (%.2f ms) · CPU %.0f%% · %.0f MB",
            fps,
            gpuLoadPercent,
            gpuMilliseconds,
            cpuPercent,
            memoryMegabytes,
        )
    }
}
