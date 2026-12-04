import Foundation

public class Translator {

    private let laraClient: Client
    public let memories: Memories
    public let glossaries: Glossaries
    public let styleguides: Styleguides
    public let documents: Documents
    public let images: ImageTranslator
    public let audio: AudioTranslator

    // MARK: - Init

    /// Init translator
    public init(accessKey: AccessKey, clientOptions: ClientOptions = ClientOptions()) {
        self.laraClient = Client(accessKey: accessKey, options: clientOptions)
        self.memories = Memories(client: laraClient)
        self.glossaries = Glossaries(client: laraClient)
        self.styleguides = Styleguides(client: laraClient)
        self.documents = Documents(client: laraClient)
        self.images = ImageTranslator(client: laraClient)
        self.audio = AudioTranslator(client: laraClient)
    }

    public init(authToken: AuthToken, clientOptions: ClientOptions = ClientOptions()) {
        self.laraClient = Client(authToken: authToken, options: clientOptions)
        self.memories = Memories(client: laraClient)
        self.glossaries = Glossaries(client: laraClient)
        self.styleguides = Styleguides(client: laraClient)
        self.documents = Documents(client: laraClient)
        self.images = ImageTranslator(client: laraClient)
        self.audio = AudioTranslator(client: laraClient)
    }

    @available(*, deprecated, message: "Use init(accessKey:) with AccessKey instead")
    public convenience init(credentials: Credentials, clientOptions: ClientOptions = ClientOptions()) {
        self.init(accessKey: credentials, clientOptions: clientOptions)
    }

    /// Set an extra header for all requests
    public func setExtraHeader(name: String, value: String) {
        laraClient.setExtraHeader(name: name, value: value)
    }

    /// Evaluate named translations for a single source.
    public func evaluate(source: EvaluateSource, reasoningEffort: EvaluateReasoningEffort? = nil) async throws -> EvaluateResponse {
        try await evaluate(source, reasoningEffort: reasoningEffort, isBatch: false)
    }

    /// Evaluate a batch and return benchmark counts and verdict rates.
    public func evaluate(sources: [EvaluateSource], reasoningEffort: EvaluateReasoningEffort? = nil) async throws -> EvaluateBatchResponse {
        try await evaluate(sources, reasoningEffort: reasoningEffort, isBatch: true)
    }

    private func evaluate<Input: Encodable, Result: Codable>(_ input: Input, reasoningEffort: EvaluateReasoningEffort?, isBatch: Bool) async throws -> Result {
        let query = reasoningEffort.map { ["reasoning_effort": $0.rawValue] }
        let response = try await laraClient.postEvaluate(body: EvaluateJSON.encode(input), query: query, isBatch: isBatch)
        return try response.decoded(as: Result.self)
    }

    // MARK: - Text translation

    /// Translate single sentence
    /// - Parameters:
    ///   - text: source string
    ///   - source: source language (optional)
    ///   - target: target language
    ///   - options: translation options
    ///   - callback: callback for streaming partial results (requires reasoning=true)
    /// - Returns: translation result
    public func translate(text: String, source: String? = nil, target: String, options: TranslateOptions?, callback: ((Any) -> Void)? = nil) async throws -> TextResult {
        try await translateAny(text: text, source: source, target: target, options: options, callback: callback)
    }

    /// Translate an array of sentences
    /// - Parameters:
    ///   - text: array of source strings
    ///   - source: source language (optional)
    ///   - target: target language
    ///   - options: translation options
    ///   - callback: callback for streaming partial results (requires reasoning=true)
    /// - Returns: translation result
    public func translate(text: [String], source: String? = nil, target: String, options: TranslateOptions?, callback: ((Any) -> Void)? = nil) async throws -> TextResult {
        try await translateAny(text: text, source: source, target: target, options: options, callback: callback)
    }

    /// Translate an array of text blocks
    /// - Parameters:
    ///   - text: array of text blocks
    ///   - source: source language (optional)
    ///   - target: target language
    ///   - options: translation options
    ///   - callback: callback for streaming partial results (requires reasoning=true)
    /// - Returns: translation result
    public func translate(text: [TextBlock], source: String? = nil, target: String, options: TranslateOptions?, callback: ((Any) -> Void)? = nil) async throws -> TextResult {
        try await translateAny(text: text, source: source, target: target, options: options, callback: callback)
    }
    
    /// Translate
    /// - Parameters:
    ///   - text: source
    ///   - source: source language (optional)
    ///   - target: target language
    ///   - options: translation options
    ///   - callback: callback for streaming partial results
    /// - Returns: translation result
    private func translateAny(text: Any, source: String? = nil, target: String, options: TranslateOptions?, callback: ((Any) -> Void)? = nil) async throws -> TextResult {

        var q: Any = text

        if let textBlocks = text as? [TextBlock] {
            q = textBlocks.map { block in
                ["text": block.text, "translatable": block.translatable]
            }
        }

        var params: [String: Any] = [
            "target": target,
            "q": q
        ]

        if let sourceLang = source {
            params["source"] = sourceLang
        }

        var headers = options?.headers ?? [:]
        if let noTrace = options?.noTrace, noTrace == true {
            headers["X-No-Trace"] = "true"
        }

        if let options = options {
            let optionParams = options.toParams()
            for (key, value) in optionParams {
                params[key] = value
            }
        }

        let response = try await laraClient.postStream(path: "/v2/translate", params: params, headers: headers, callback: callback)
        return try response.decoded(as: TextResult.self)
    }

    // MARK - Supported languages
    public func getLanguages() async throws -> [String] {
        let response = try await laraClient.get(path: "/v2/languages")
        return try response.decoded(as: [String].self)
    }

    // MARK: - Language Detection

    public func detect(text: String, hint: String? = nil, passlist: [String]? = nil) async throws -> DetectResult {
        try await detectAny(text: text, hint: hint, passlist: passlist)
    }

    public func detect(text: [String], hint: String? = nil, passlist: [String]? = nil) async throws -> DetectResult {
        try await detectAny(text: text, hint: hint, passlist: passlist)
    }

    private func detectAny(text: Any, hint: String? = nil, passlist: [String]? = nil) async throws -> DetectResult {
        var params: [String: Any] = [
            "q": text
        ]

        if let hint = hint {
            params["hint"] = hint
        }

        if let passlist = passlist, !passlist.isEmpty {
            params["passlist"] = passlist
        }

        let response = try await laraClient.post(path: "/v2/detect/language", params: params)
        return try response.decoded(as: DetectResult.self)
    }

    // MARK: - Profanity Detection

    /// Detect profanities in the given text
    /// - Parameters:
    ///   - text: text to check for profanities
    ///   - language: language code (e.g. "en")
    ///   - contentType: content type — .text, .html, .xml, or .xliff
    /// - Returns: profanity detection result
    public func detectProfanities(text: String, language: String, contentType: ContentType = .text) async throws -> ProfanityDetectResult {
        let params: [String: Any] = [
            "text": text,
            "language": language,
            "content_type": contentType.rawValue
        ]

        let response = try await laraClient.post(path: "/v2/detect/profanities", params: params)
        return try response.decoded(as: ProfanityDetectResult.self)
    }

    // MARK: - Quality Estimation

    public func qualityEstimation(source: String, target: String, sentence: String, translation: String) async throws -> QualityEstimationResult {
        let params: [String: Any] = [
            "source": source,
            "target": target,
            "sentence": sentence,
            "translation": translation
        ]

        let response = try await laraClient.post(path: "/v2/detect/quality-estimation", params: params)
        return try response.decoded(as: QualityEstimationResult.self)
    }

    public func qualityEstimation(source: String, target: String, sentence: [String], translation: [String]) async throws -> [QualityEstimationResult] {
        let params: [String: Any] = [
            "source": source,
            "target": target,
            "sentence": sentence,
            "translation": translation
        ]

        let response = try await laraClient.post(path: "/v2/detect/quality-estimation", params: params)
        return try response.decoded(as: [QualityEstimationResult].self)
    }
}
