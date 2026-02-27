@testable import Nodal
import Foundation
import Testing

@MainActor
@Suite(.serialized)
struct XMLValueNumberPerformanceTests {
    private let sampleCount = 100_000
    private let rounds = 5

    @Test func intPerformance() throws {
        let samples = Self.makeSignedSamples(maxMagnitude: 9_000_000, count: sampleCount)
        try runSignedPerformanceTest(typeName: "Int", samples: samples) { string, node in
            try Int(xmlStringValue: string, for: node)
        }
    }

    @Test func int8Performance() throws {
        let samples = Self.makeSignedSamples(maxMagnitude: 120, count: sampleCount)
        try runSignedPerformanceTest(typeName: "Int8", samples: samples) { string, node in
            try Int8(xmlStringValue: string, for: node)
        }
    }

    @Test func int16Performance() throws {
        let samples = Self.makeSignedSamples(maxMagnitude: 30_000, count: sampleCount)
        try runSignedPerformanceTest(typeName: "Int16", samples: samples) { string, node in
            try Int16(xmlStringValue: string, for: node)
        }
    }

    @Test func int32Performance() throws {
        let samples = Self.makeSignedSamples(maxMagnitude: 2_000_000_000, count: sampleCount)
        try runSignedPerformanceTest(typeName: "Int32", samples: samples) { string, node in
            try Int32(xmlStringValue: string, for: node)
        }
    }

    @Test func int64Performance() throws {
        let samples = Self.makeSignedSamples(maxMagnitude: 9_000_000_000_000_000, count: sampleCount)
        try runSignedPerformanceTest(typeName: "Int64", samples: samples) { string, node in
            try Int64(xmlStringValue: string, for: node)
        }
    }

    @Test func uintPerformance() throws {
        let samples = Self.makeUnsignedSamples(maxValue: 18_000_000, count: sampleCount)
        try runUnsignedPerformanceTest(typeName: "UInt", samples: samples) { string, node in
            try UInt(xmlStringValue: string, for: node)
        }
    }

    @Test func uint8Performance() throws {
        let samples = Self.makeUnsignedSamples(maxValue: 250, count: sampleCount)
        try runUnsignedPerformanceTest(typeName: "UInt8", samples: samples) { string, node in
            try UInt8(xmlStringValue: string, for: node)
        }
    }

    @Test func uint16Performance() throws {
        let samples = Self.makeUnsignedSamples(maxValue: 60_000, count: sampleCount)
        try runUnsignedPerformanceTest(typeName: "UInt16", samples: samples) { string, node in
            try UInt16(xmlStringValue: string, for: node)
        }
    }

    @Test func uint32Performance() throws {
        let samples = Self.makeUnsignedSamples(maxValue: 4_000_000_000, count: sampleCount)
        try runUnsignedPerformanceTest(typeName: "UInt32", samples: samples) { string, node in
            try UInt32(xmlStringValue: string, for: node)
        }
    }

    @Test func uint64Performance() throws {
        let samples = Self.makeUnsignedSamples(maxValue: 18_000_000_000_000_000, count: sampleCount)
        try runUnsignedPerformanceTest(typeName: "UInt64", samples: samples) { string, node in
            try UInt64(xmlStringValue: string, for: node)
        }
    }

    private func runSignedPerformanceTest<T: FixedWidthInteger>(
        typeName: String,
        samples: [String],
        conversion: (String, Node) throws -> T
    ) throws {
        let document = Document()
        let node = document.makeDocumentElement(name: "root")

        var timesNanos: [Double] = []
        timesNanos.reserveCapacity(rounds)

        for _ in 0 ..< rounds {
            let start = ContinuousClock.now
            var checksum: Int = 0
            for sample in samples {
                let value = try conversion(sample, node)
                checksum = checksum &* 1_664_525 &+ Int(truncatingIfNeeded: value) &+ 1_013_904_223
            }
            Self.blackHole(checksum)
            let elapsed = start.duration(to: .now)
            timesNanos.append(Self.nanoseconds(for: elapsed))
        }

        #expect(timesNanos.count == rounds)
        Self.printSummary(typeName: typeName, timesNanos: timesNanos, samplesPerRound: samples.count)
    }

    private func runUnsignedPerformanceTest<T: FixedWidthInteger & UnsignedInteger>(
        typeName: String,
        samples: [String],
        conversion: (String, Node) throws -> T
    ) throws {
        let document = Document()
        let node = document.makeDocumentElement(name: "root")

        var timesNanos: [Double] = []
        timesNanos.reserveCapacity(rounds)

        for _ in 0 ..< rounds {
            let start = ContinuousClock.now
            var checksum: UInt = 0
            for sample in samples {
                let value = try conversion(sample, node)
                checksum = checksum &* 1_664_525 &+ UInt(truncatingIfNeeded: value) &+ 1_013_904_223
            }
            Self.blackHole(checksum)
            let elapsed = start.duration(to: .now)
            timesNanos.append(Self.nanoseconds(for: elapsed))
        }

        #expect(timesNanos.count == rounds)
        Self.printSummary(typeName: typeName, timesNanos: timesNanos, samplesPerRound: samples.count)
    }

    private static func makeSignedSamples(maxMagnitude: Int64, count: Int) -> [String] {
        precondition(maxMagnitude > 1)
        return (0 ..< count).map { index in
            let magnitude = Int64((index % Int(maxMagnitude - 1)) + 1)
            return index.isMultiple(of: 2) ? "\(magnitude)" : "-\(magnitude)"
        }
    }

    private static func makeUnsignedSamples(maxValue: UInt64, count: Int) -> [String] {
        precondition(maxValue > 0)
        return (0 ..< count).map { index in
            let value = UInt64(index % Int(maxValue + 1))
            return String(value)
        }
    }

    private static func nanoseconds(for duration: Duration) -> Double {
        let components = duration.components
        return Double(components.seconds) * 1_000_000_000 + Double(components.attoseconds) / 1_000_000_000
    }

    private static func printSummary(typeName: String, timesNanos: [Double], samplesPerRound: Int) {
        let minNanos = timesNanos.min() ?? 0
        let avgNanos = timesNanos.reduce(0, +) / Double(timesNanos.count)
        let minPerSample = minNanos / Double(samplesPerRound)
        let avgPerSample = avgNanos / Double(samplesPerRound)

        print(
            "[XMLValue perf] \(typeName) | rounds: \(timesNanos.count) | samples: \(samplesPerRound) | " +
                "min: \(Self.formatMilliseconds(minNanos)) ms | avg: \(Self.formatMilliseconds(avgNanos)) ms | " +
                "min/sample: \(String(format: "%.2f", minPerSample)) ns | avg/sample: \(String(format: "%.2f", avgPerSample)) ns"
        )
    }

    private static func formatMilliseconds(_ nanoseconds: Double) -> String {
        String(format: "%.3f", nanoseconds / 1_000_000)
    }

    @inline(never)
    private static func blackHole<T>(_ value: T) {
        withUnsafePointer(to: value) { _ = $0 }
    }
}
