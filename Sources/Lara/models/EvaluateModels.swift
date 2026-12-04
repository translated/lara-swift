import Foundation

/// A model map keyed by the exact spelling supplied by the caller.
public struct EvaluateModels<Value>: Sequence {
    private var values: [NSString: Value] = [:]

    public init(_ entries: [(String, Value)]) {
        for (name, value) in entries {
            values[name as NSString] = value
        }
    }

    public var count: Int { values.count }
    public var keys: [String] { values.keys.map { $0 as String } }
    public subscript(_ name: String) -> Value? { values[name as NSString] }

    public func makeIterator() -> AnyIterator<(key: String, value: Value)> {
        var iterator = values.makeIterator()
        return AnyIterator { iterator.next().map { ($0.key as String, $0.value) } }
    }
}

private struct ModelKey: CodingKey {
    let stringValue: String
    init(stringValue: String) { self.stringValue = stringValue }
    var intValue: Int? { nil }
    init?(intValue: Int) { nil }
}

extension EvaluateModels: Encodable where Value: Encodable {
    public func encode(to encoder: Encoder) throws {
        var object = encoder.container(keyedBy: ModelKey.self)
        if Set(keys).count == count {
            for (name, value) in self {
                try object.encode(value, forKey: ModelKey(stringValue: name))
            }
            return
        }
        guard let maps = encoder.userInfo[EvaluateJSON.exactKeys] as? EvaluateJSON.ModelMaps else {
            throw EncodingError.invalidValue(self, .init(codingPath: encoder.codingPath,
                debugDescription: "Use EvaluateJSON.encode to preserve canonically equivalent model names."))
        }
        var names: [String] = []
        for (name, value) in self {
            try object.encode(value, forKey: ModelKey(stringValue: String(names.count)))
            names.append(name)
        }
        maps.replacements.append((encoder.codingPath, names))
    }
}

extension EvaluateModels: Decodable, EvaluateJSONDecodable where Value: Decodable {
    public init(from decoder: Decoder) throws {
        if let json = decoder.userInfo[EvaluateJSON.exactKeys] as? EvaluateJSON.OriginalJSON {
            let map = try EvaluateJSON.object(in: json.root, at: decoder.codingPath)
            if Set(map.allKeys as! [String]).count != map.count {
                // Swift's keyed container combines these names. Read these entries by exact key.
                for (key, child) in map {
                    let data = try JSONSerialization.data(withJSONObject: child, options: .fragmentsAllowed)
                    values[key as! NSString] = try EvaluateJSON.decode(Value.self, from: data)
                }
                return
            }
        }
        let object = try decoder.container(keyedBy: ModelKey.self)
        for key in object.allKeys {
            values[key.stringValue as NSString] = try object.decode(Value.self, forKey: key)
        }
    }
}
