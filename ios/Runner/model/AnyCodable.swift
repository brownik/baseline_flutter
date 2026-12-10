import Foundation

public struct AnyCodable: Codable {
    public let value: Any?
    
    public init(_ value: Any?) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if container.decodeNil() {
            self.value = nil
        } else if let boolVal = try? container.decode(Bool.self) {
            self.value = boolVal
        } else if let intVal = try? container.decode(Int.self) {
            self.value = intVal
        } else if let doubleVal = try? container.decode(Double.self) {
            self.value = doubleVal
        } else if let stringVal = try? container.decode(String.self) {
            self.value = stringVal
        } else if let arrayVal = try? container.decode([AnyCodable].self) {
            self.value = arrayVal.map { $0.value }
        } else if let dictVal = try? container.decode([String: AnyCodable].self) {
            self.value = dictVal.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON structure")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case nil:
            try container.encodeNil()
        // JSONSerialization을 거친 숫자는 NSNumber라 0/1이 Bool case에 걸린다. 실제 Bool(CFBoolean)만 Bool로 인코딩
        case let number as NSNumber where CFGetTypeID(number) != CFBooleanGetTypeID():
            if CFNumberIsFloatType(number) {
                try container.encode(number.doubleValue)
            } else {
                try container.encode(number.int64Value)
            }
        case let boolVal as Bool:
            try container.encode(boolVal)
        case let intVal as Int:
            try container.encode(intVal)
        case let doubleVal as Double:
            try container.encode(doubleVal)
        case let stringVal as String:
            try container.encode(stringVal)
        case let arrayVal as [Any?]:
            try container.encode(arrayVal.map { AnyCodable($0) })
        case let dictVal as [String: Any?]:
            try container.encode(dictVal.mapValues { AnyCodable($0) })
        default:
            throw EncodingError.invalidValue(value ?? "nil", EncodingError.Context(codingPath: container.codingPath, debugDescription: "Unsupported value"))
        }
    }
}

extension AnyCodable {
    func toJsonObject() -> Any? {
        switch value {
        case let dictionary as [String: AnyCodable]:
            return dictionary.mapValues { $0.toJsonObject() }
            
        case let array as [AnyCodable]:
            return array.map { $0.toJsonObject() }
            
        case let number as NSNumber:
            return number
            
        case let string as String:
            return string
            
        case let bool as Bool:
            return bool
            
        case let int as Int:
            return int
            
        case let double as Double:
            return double
            
        case let float as Float:
            return float
            
        case let null as NSNull:
            return null
            
        case Optional<Any>.none:
            return nil
            
        default:
            return value // 최대한 그대로 리턴
        }
    }
}
