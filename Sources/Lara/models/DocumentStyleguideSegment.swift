public struct DocumentStyleguideSegment: Codable {
    public let contentType: String
    public let sourceLanguage: String
    public let translation: [TextBlock]
    public let adaptedTo: [String]?
    public let glossaries: [String]?
    public let adaptedToMatches: [[NGMemoryMatch]]?
    public let glossariesMatches: [[NGGlossaryMatch]]?
    public let styleguideResults: Results?
    public let warnings: TextWarnings?

    private enum CodingKeys: String, CodingKey {
        case contentType = "content_type"
        case sourceLanguage = "source_language"
        case translation, glossaries, warnings
        case adaptedTo = "adapted_to"
        case adaptedToMatches = "adapted_to_matches"
        case glossariesMatches = "glossaries_matches"
        case styleguideResults = "styleguide_results"
    }

    public struct Results: Codable {
        public let originalTranslation: [TextBlock]
        public let changes: [StyleguideChange]

        private enum CodingKeys: String, CodingKey {
            case originalTranslation = "original_translation"
            case changes
        }
    }
}
