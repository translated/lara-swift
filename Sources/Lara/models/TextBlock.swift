import Foundation

public class TextBlock: Codable {
    public var text: String
    public var translatable: Bool

    public init(text: String, translatable: Bool = true) {
        self.text = text
        self.translatable = translatable
    }

    public required init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        text = try fields.decode(String.self, forKey: .text)
        translatable = try fields.decodeIfPresent(Bool.self, forKey: .translatable) ?? true
    }

    /// Returns the dictionary representation used for API calls
    public var apiRepresentation: [String: Any] {
        ["text": text, "translatable": translatable]
    }
}
