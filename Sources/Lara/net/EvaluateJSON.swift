import Foundation

// Route the SDK's regular response decoder through the exact-key codec for evaluation types.
protocol EvaluateJSONDecodable: Decodable {}

/// JSON codec for evaluation requests, responses, and model maps.
/// Use it in place of Foundation's standard codec when model names may be canonically equivalent.
public enum EvaluateJSON {
    static let exactKeys = CodingUserInfoKey(rawValue: "Lara.evaluateExactKeys")!

    // Confined to one synchronous encode. Maps with colliding Swift keys use numeric
    // placeholders. Children register first so their paths still resolve during restoration.
    final class ModelMaps: @unchecked Sendable {
        var replacements: [(path: [CodingKey], names: [String])] = []
    }

    // JSONSerialization creates an immutable Foundation tree when no mutable options are supplied.
    struct OriginalJSON: @unchecked Sendable {
        let root: Any
    }

    // Follow Codable's path in the Foundation tree without bridging its keys to Swift String.
    static func object(in root: Any, at path: [CodingKey]) throws -> NSDictionary {
        var node: Any? = root
        for key in path {
            if let array = node as? NSArray, let index = key.intValue, (0..<array.count).contains(index) {
                node = array[index]
            } else {
                node = (node as? NSDictionary)?.object(forKey: key.stringValue as NSString)
            }
        }
        guard let object = node as? NSDictionary else {
            throw DecodingError.typeMismatch(NSDictionary.self, .init(codingPath: path, debugDescription: "Expected a model map"))
        }
        return object
    }

    public static func encode<T: Encodable>(_ value: T) throws -> Data {
        let encoder = JSONEncoder()
        let maps = ModelMaps()
        encoder.userInfo[exactKeys] = maps
        let data = try encoder.encode(value)
        guard !maps.replacements.isEmpty else { return data }
        let root = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed, .mutableContainers])
        for (path, names) in maps.replacements {
            guard let map = try object(in: root, at: path) as? NSMutableDictionary else {
                throw EncodingError.invalidValue(value, .init(codingPath: path, debugDescription: "Expected a mutable model map"))
            }
            let entries = map.copy() as! NSDictionary
            map.removeAllObjects()
            for (index, name) in names.enumerated() {
                guard let child = entries[String(index)] else {
                    throw EncodingError.invalidValue(value, .init(codingPath: path, debugDescription: "Missing encoded model"))
                }
                map.setObject(child, forKey: name as NSString)
            }
        }
        return try JSONSerialization.data(withJSONObject: root, options: .fragmentsAllowed)
    }

    public static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        let decoder = JSONDecoder()
        decoder.userInfo[exactKeys] = try OriginalJSON(root: JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed))
        return try decoder.decode(type, from: data)
    }
}
