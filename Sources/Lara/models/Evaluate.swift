import Foundation

public enum EvaluateReasoningEffort: String, Codable {
    case low, medium, high
}

public struct EvaluateSource: Encodable {
    public struct Model: Encodable {
        public let translation: String

        public init(translation: String) {
            self.translation = translation
        }
    }

    public let source: String
    public let sourceLanguage: String
    public let targetLanguage: String
    public let translations: EvaluateModels<Model>
    /// Legacy request alias for translations.
    public var models: EvaluateModels<Model> { translations }

    /// Omit to select accessible memories, or pass an empty array to disable memory matches.
    public var adaptTo: [String]?
    public var glossaries: [String]?
    public var styleguideId: String?
    public var contextDescription: [String]?

    /// For canonically equivalent names, use the modelEntries initializer before building a Swift dictionary.
    public init(source: String, sourceLanguage: String, targetLanguage: String, translations: [String: Model],
                adaptTo: [String]? = nil, glossaries: [String]? = nil, styleguideId: String? = nil,
                contextDescription: [String]? = nil) {
        self.init(source: source, sourceLanguage: sourceLanguage, targetLanguage: targetLanguage,
                  modelEntries: translations.map { ($0.key, $0.value) }, adaptTo: adaptTo, glossaries: glossaries,
                  styleguideId: styleguideId, contextDescription: contextDescription)
    }

    public init(source: String, sourceLanguage: String, targetLanguage: String, models: [String: Model],
                adaptTo: [String]? = nil, glossaries: [String]? = nil, styleguideId: String? = nil,
                contextDescription: [String]? = nil) {
        self.init(source: source, sourceLanguage: sourceLanguage, targetLanguage: targetLanguage,
                  translations: models, adaptTo: adaptTo, glossaries: glossaries, styleguideId: styleguideId,
                  contextDescription: contextDescription)
    }

    /// Use entries when distinct model names can be canonically equivalent Swift strings.
    public init(source: String, sourceLanguage: String, targetLanguage: String, modelEntries: [(String, Model)],
                adaptTo: [String]? = nil, glossaries: [String]? = nil, styleguideId: String? = nil,
                contextDescription: [String]? = nil) {
        self.source = source
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.translations = EvaluateModels(modelEntries)
        self.adaptTo = adaptTo
        self.glossaries = glossaries
        self.styleguideId = styleguideId
        self.contextDescription = contextDescription
    }

    private enum CodingKeys: String, CodingKey {
        case source, translations, glossaries
        case sourceLanguage = "source_language"
        case targetLanguage = "target_language"
        case adaptTo = "adapt_to"
        case styleguideId = "styleguide_id"
        case contextDescription = "context_description"
    }
}

public enum EvaluateVerdict: String, Codable {
    case pass = "PASS"
    case fail = "FAIL"
    case unknown = "UNKNOWN"
}

public struct EvaluateResult: Codable, EvaluateJSONDecodable {
    public struct Model: Codable {
        public let translation: String
        public let verdict: EvaluateVerdict
    }

    public let id: String
    public let source: String
    public let sourceLanguage: String
    public let targetLanguage: String
    public let status: String
    public let translations: EvaluateModels<Model>?
    public let explanation: String?

    private enum CodingKeys: String, CodingKey {
        case id, source, status, translations, explanation
        case sourceLanguage = "source_language"
        case targetLanguage = "target_language"
    }
}

public struct EvaluateSummary: Codable, EvaluateJSONDecodable {
    public struct ConfidenceInterval: Codable {
        public let lower: Double
        public let upper: Double
    }

    /// Verdict rates range from 0 to 1 and are nil when no sources complete.
    public struct Rates: Codable {
        public let passRate: Double?
        public let failRate: Double?
        public let unknownRate: Double?
        public let marginOfError: Double?
        public let confidenceInterval: ConfidenceInterval?

        private enum CodingKeys: String, CodingKey {
            case passRate = "pass_rate"
            case failRate = "fail_rate"
            case unknownRate = "unknown_rate"
            case marginOfError = "margin_of_error"
            case confidenceInterval = "confidence_interval"
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(passRate, forKey: .passRate)
            try container.encode(failRate, forKey: .failRate)
            try container.encode(unknownRate, forKey: .unknownRate)
            try container.encode(marginOfError, forKey: .marginOfError)
            try container.encode(confidenceInterval, forKey: .confidenceInterval)
        }
    }

    public let winner: String?
    /// Z-score for the lead over the runner-up, when defined.
    public let winnerConfidence: Double?
    public let totalSources: Int
    public let completedSources: Int
    public let translations: EvaluateModels<Rates>

    private enum CodingKeys: String, CodingKey {
        case winner
        case winnerConfidence = "winner_confidence"
        case totalSources = "total_sources"
        case completedSources = "completed_sources"
        case translations
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if translations.count > 1 {
            try container.encode(winner, forKey: .winner)
            try container.encode(winnerConfidence, forKey: .winnerConfidence)
        }
        try container.encode(totalSources, forKey: .totalSources)
        try container.encode(completedSources, forKey: .completedSources)
        try container.encode(translations, forKey: .translations)
    }
}

public struct EvaluateResponse: Codable, EvaluateJSONDecodable {
    public let results: [EvaluateResult]
}

public struct EvaluateBatchResponse: Codable, EvaluateJSONDecodable {
    public let results: [EvaluateResult]
    public let summary: EvaluateSummary
}
