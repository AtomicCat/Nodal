import Foundation

private enum XMLIntegerParser {
    static func parseSigned<T: FixedWidthInteger & SignedInteger>(_ string: String, as: T.Type) -> T? {
        string.withCString { pointer in
            var cursor = pointer
            let first = UInt8(bitPattern: cursor.pointee)
            guard first != 0 else { return nil }

            var isNegative = false
            if first == 45 { // "-"
                isNegative = true
                cursor = cursor.advanced(by: 1)
            } else if first == 43 { // "+"
                cursor = cursor.advanced(by: 1)
            }

            let current = UInt8(bitPattern: cursor.pointee)
            guard current != 0 else { return nil }

            let maxMagnitude = UInt64(T.max)
            let limit = isNegative ? (maxMagnitude &+ 1) : maxMagnitude
            var magnitude: UInt64 = 0

            while true {
                let byte = UInt8(bitPattern: cursor.pointee)
                if byte == 0 { break }
                guard byte >= 48 && byte <= 57 else { return nil }
                let digit = UInt64(byte - 48)
                guard magnitude <= (limit - digit) / 10 else { return nil }
                magnitude = (magnitude * 10) + digit
                cursor = cursor.advanced(by: 1)
            }

            if isNegative {
                if magnitude == (maxMagnitude &+ 1) {
                    return T.min
                }
                guard let value = T(exactly: magnitude) else { return nil }
                return -value
            }

            return T(exactly: magnitude)
        }
    }

    static func parseUnsigned<T: FixedWidthInteger & UnsignedInteger>(_ string: String, as: T.Type) -> T? {
        string.withCString { pointer in
            var cursor = pointer
            let first = UInt8(bitPattern: cursor.pointee)
            guard first != 0 else { return nil }

            if first == 43 { // "+"
                cursor = cursor.advanced(by: 1)
            }

            let current = UInt8(bitPattern: cursor.pointee)
            guard current != 0 else { return nil }

            let limit = UInt64(T.max)
            var value: UInt64 = 0

            while true {
                let byte = UInt8(bitPattern: cursor.pointee)
                if byte == 0 { break }
                guard byte >= 48 && byte <= 57 else { return nil }
                let digit = UInt64(byte - 48)
                guard value <= (limit - digit) / 10 else { return nil }
                value = (value * 10) + digit
                cursor = cursor.advanced(by: 1)
            }

            return T(exactly: value)
        }
    }
}

extension String: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { self }
    public init(xmlStringValue: String, for node: Node) throws { self = xmlStringValue }
}

extension Bool: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { self ? "true" : "false" }

    public init(xmlStringValue: String, for node: Node) throws {
        switch xmlStringValue {
        case "true", "1": self = true
        case "false", "0": self = false
        default: throw XMLValueError.invalidFormat(expected: "Boolean", found: xmlStringValue)
        }
    }
}

extension Double: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let double = Double(xmlStringValue) else {
            throw XMLValueError.invalidFormat(expected: "Double", found: xmlStringValue)
        }
        self = double
    }
}

extension Float: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let float = Float(xmlStringValue) else {
            throw XMLValueError.invalidFormat(expected: "Float", found: xmlStringValue)
        }
        self = float
    }
}

extension Int: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let int = XMLIntegerParser.parseSigned(xmlStringValue, as: Int.self) else {
            throw XMLValueError.invalidFormat(expected: "Int", found: xmlStringValue)
        }
        self = int
    }
}

extension Int8: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseSigned(xmlStringValue, as: Int8.self) else {
            throw XMLValueError.invalidFormat(expected: "Int8", found: xmlStringValue)
        }
        self = value
    }
}

extension Int16: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseSigned(xmlStringValue, as: Int16.self) else {
            throw XMLValueError.invalidFormat(expected: "Int16", found: xmlStringValue)
        }
        self = value
    }
}

extension Int32: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseSigned(xmlStringValue, as: Int32.self) else {
            throw XMLValueError.invalidFormat(expected: "Int32", found: xmlStringValue)
        }
        self = value
    }
}

extension Int64: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseSigned(xmlStringValue, as: Int64.self) else {
            throw XMLValueError.invalidFormat(expected: "Int64", found: xmlStringValue)
        }
        self = value
    }
}

extension UInt: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseUnsigned(xmlStringValue, as: UInt.self) else {
            throw XMLValueError.invalidFormat(expected: "UInt", found: xmlStringValue)
        }
        self = value
    }
}

extension UInt8: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseUnsigned(xmlStringValue, as: UInt8.self) else {
            throw XMLValueError.invalidFormat(expected: "UInt8", found: xmlStringValue)
        }
        self = value
    }
}

extension UInt16: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseUnsigned(xmlStringValue, as: UInt16.self) else {
            throw XMLValueError.invalidFormat(expected: "UInt16", found: xmlStringValue)
        }
        self = value
    }
}

extension UInt32: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseUnsigned(xmlStringValue, as: UInt32.self) else {
            throw XMLValueError.invalidFormat(expected: "UInt32", found: xmlStringValue)
        }
        self = value
    }
}

extension UInt64: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { String(self) }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = XMLIntegerParser.parseUnsigned(xmlStringValue, as: UInt64.self) else {
            throw XMLValueError.invalidFormat(expected: "UInt64", found: xmlStringValue)
        }
        self = value
    }
}

extension UUID: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { uuidString }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let value = UUID(uuidString: xmlStringValue) else {
            throw XMLValueError.invalidFormat(expected: "UUID", found: xmlStringValue)
        }
        self = value
    }
}

extension URL: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String { absoluteString }

    public init(xmlStringValue: String, for node: Node) throws {
        guard let url = URL(string: xmlStringValue) else {
            throw XMLValueError.invalidFormat(expected: "URL", found: xmlStringValue)
        }
        self = url
    }
}

extension Date: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String {
        node.document.dateFormat.encode(self)
    }

    public init(xmlStringValue: String, for node: Node) throws {
        self = try node.document.dateFormat.decode(xmlStringValue)
    }
}

extension Data: XMLValueCodable {
    public func xmlStringValue(for node: Node) -> String {
        node.document.dataFormat.encode(self)
    }

    public init(xmlStringValue: String, for node: Node) throws {
        self = try node.document.dataFormat.decode(xmlStringValue)
    }
}

extension RawRepresentable where RawValue: XMLValueEncodable {
    public func xmlStringValue(for node: Node) -> String {
        rawValue.xmlStringValue(for: node)
    }
}

extension RawRepresentable where RawValue: XMLValueDecodable {
    public init(xmlStringValue string: String, for node: Node) throws {
        let raw = try RawValue(xmlStringValue: string, for: node)
        guard let value = Self(rawValue: raw) else {
            throw XMLValueError.invalidFormat(expected: "\(String(describing: Self.self))", found: string)
        }
        self = value
    }
}
