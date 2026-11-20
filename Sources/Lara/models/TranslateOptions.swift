import Foundation

public enum Priority: String {
    case normal
    case background
}

public enum UseCache: String {
    case yes
    case no
    case overwrite
}

public enum ReasoningEffort: String, Codable {
    case low
    case medium
    case high
}

public enum TranslationStyle: String, Codable {
    case faithful
    case fluid
    case creative
}

public enum ProfanitiesDetect: String {
    case target
    case sourceTarget = "source_target"
}

public enum ProfanitiesHandling: String {
    case detect
    case avoid
    case hide
}

public enum ContentType: String {
    case text = "text/plain"
    case html = "text/html"
    case xml = "text/xml"
    case xliff = "application/xliff+xml"
}

public enum TranslationMetadata {
    case string(String)
    case object([String: Any])
}

public struct TranslateOptions {
    public var sourceHint: String?
    /// If true, require support for exact source and target language variants (e.g. en-AU);
    /// otherwise, base language support (e.g. en) is sufficient.
    public var strictLanguages: Bool?
    public var adaptTo: [String]?
    public var glossaries: [String]?
    public var instructions: [String]?
    public var contentType: String?
    /// This parameter is deprecated.
    @available(*, deprecated, message: "This parameter is deprecated.")
    public var multiline: Bool?
    public var timeoutMs: Int64?
    public var priority: Priority?
    public var useCache: UseCache?
    public var cacheTTL: Int?
    public var noTrace: Bool?
    public var verbose: Bool?
    public var headers: [String: String]?
    public var style: TranslationStyle?
    public var reasoning: Bool?
    /// Requires reasoning=true. Leave nil to use the server default.
    public var reasoningEffort: ReasoningEffort?
    /// Non-empty image context requires reasoning=true. Image validation is performed by the API.
    public var imageContext: ImageContextValue?
    public var metadata: TranslationMetadata?
    public var profanitiesDetect: ProfanitiesDetect?
    public var profanitiesHandling: ProfanitiesHandling?
    public var styleguideId: String?
    public var styleguideReasoning: Bool?
    public var styleguideExplanationLanguage: String?

    public init(sourceHint: String? = nil,
                adaptTo: [String]? = nil,
                glossaries: [String]? = nil,
                instructions: [String]? = nil,
                contentType: String? = nil,
                timeoutMs: Int64? = nil,
                priority: Priority? = nil,
                useCache: UseCache? = nil,
                cacheTTL: Int? = nil,
                noTrace: Bool? = nil,
                verbose: Bool? = nil,
                headers: [String: String]? = nil,
                style: TranslationStyle? = nil,
                reasoning: Bool? = nil,
                reasoningEffort: ReasoningEffort? = nil,
                imageContext: ImageContextValue? = nil,
                metadata: TranslationMetadata? = nil,
                profanitiesDetect: ProfanitiesDetect? = nil,
                profanitiesHandling: ProfanitiesHandling? = nil,
                styleguideId: String? = nil,
                styleguideReasoning: Bool? = nil,
                styleguideExplanationLanguage: String? = nil,
                strictLanguages: Bool? = nil) {
        self.sourceHint = sourceHint
        self.strictLanguages = strictLanguages
        self.adaptTo = adaptTo
        self.glossaries = glossaries
        self.instructions = instructions
        self.contentType = contentType
        self.timeoutMs = timeoutMs
        self.priority = priority
        self.useCache = useCache
        self.cacheTTL = cacheTTL
        self.noTrace = noTrace
        self.verbose = verbose
        self.headers = headers
        self.style = style
        self.reasoning = reasoning
        self.reasoningEffort = reasoningEffort
        self.imageContext = imageContext
        self.metadata = metadata
        self.profanitiesDetect = profanitiesDetect
        self.profanitiesHandling = profanitiesHandling
        self.styleguideId = styleguideId
        self.styleguideReasoning = styleguideReasoning
        self.styleguideExplanationLanguage = styleguideExplanationLanguage
    }

    /// - Parameter multiline: Deprecated.
    @available(*, deprecated, message: "The multiline parameter is deprecated.")
    public init(sourceHint: String? = nil,
                adaptTo: [String]? = nil,
                glossaries: [String]? = nil,
                instructions: [String]? = nil,
                contentType: String? = nil,
                multiline: Bool?,
                timeoutMs: Int64? = nil,
                priority: Priority? = nil,
                useCache: UseCache? = nil,
                cacheTTL: Int? = nil,
                noTrace: Bool? = nil,
                verbose: Bool? = nil,
                headers: [String: String]? = nil,
                style: TranslationStyle? = nil,
                reasoning: Bool? = nil,
                reasoningEffort: ReasoningEffort? = nil,
                imageContext: ImageContextValue? = nil,
                metadata: TranslationMetadata? = nil,
                profanitiesDetect: ProfanitiesDetect? = nil,
                profanitiesHandling: ProfanitiesHandling? = nil,
                styleguideId: String? = nil,
                styleguideReasoning: Bool? = nil,
                styleguideExplanationLanguage: String? = nil,
                strictLanguages: Bool? = nil) {
        self.init(sourceHint: sourceHint,
                  adaptTo: adaptTo,
                  glossaries: glossaries,
                  instructions: instructions,
                  contentType: contentType,
                  timeoutMs: timeoutMs,
                  priority: priority,
                  useCache: useCache,
                  cacheTTL: cacheTTL,
                  noTrace: noTrace,
                  verbose: verbose,
                  headers: headers,
                  style: style,
                  reasoning: reasoning,
                  reasoningEffort: reasoningEffort,
                  imageContext: imageContext,
                  metadata: metadata,
                  profanitiesDetect: profanitiesDetect,
                  profanitiesHandling: profanitiesHandling,
                  styleguideId: styleguideId,
                  styleguideReasoning: styleguideReasoning,
                  styleguideExplanationLanguage: styleguideExplanationLanguage,
                  strictLanguages: strictLanguages)
        self.multiline = multiline
    }

    public func toParams() -> [String: Any] {
        var params = [String: Any]()

        if let strictLanguages = self.strictLanguages {
            params["strict_languages"] = strictLanguages
        }
        if let sourceHint = self.sourceHint {
            params["source_hint"] = sourceHint
        }
        if let adaptTo = self.adaptTo {
            params["adapt_to"] = adaptTo
        }
        if let glossaries = self.glossaries {
            params["glossaries"] = glossaries
        }
        if let instructions = self.instructions {
            params["instructions"] = instructions
        }
        if let contentType = self.contentType {
            params["content_type"] = contentType
        }
        if let multiline = self.multiline {
            params["multiline"] = multiline
        }
        if let timeoutMs = self.timeoutMs {
            params["timeout"] = timeoutMs
        }
        if let priority = self.priority {
            params["priority"] = priority.rawValue
        }
        if let useCache = self.useCache {
            params["use_cache"] = useCache.rawValue
        }
        if let cacheTTL = self.cacheTTL {
            params["cache_ttl"] = cacheTTL
        }
        if let verbose = self.verbose {
            params["verbose"] = verbose
        }
        if let style = self.style {
            params["style"] = style.rawValue
        }
        if let reasoning = self.reasoning {
            params["reasoning"] = reasoning
        }
        if let reasoningEffort = self.reasoningEffort {
            params["effort"] = reasoningEffort.rawValue
        }
        if let imageContext = self.imageContext {
            params["image_context"] = imageContext.toJSON()
        }
        if let metadata = self.metadata {
            switch metadata {
            case .string(let value):
                params["metadata"] = value
            case .object(let value):
                params["metadata"] = value
            }
        }
        if let profanitiesDetect = self.profanitiesDetect {
            params["profanities_detect"] = profanitiesDetect.rawValue
        }
        if let profanitiesHandling = self.profanitiesHandling {
            params["profanities_handling"] = profanitiesHandling.rawValue
        }
        if let styleguideId = self.styleguideId {
            params["styleguide_id"] = styleguideId
        }
        if let styleguideReasoning = self.styleguideReasoning {
            params["styleguide_reasoning"] = styleguideReasoning
        }
        if let styleguideExplanationLanguage = self.styleguideExplanationLanguage {
            params["styleguide_explanation_language"] = styleguideExplanationLanguage
        }

        return params
    }
}
