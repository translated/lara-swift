import Foundation

public struct ClientOptions {

    public static let DEFAULT_URL = "https://api.laratranslate.com"

    private let serverUrlString: String
    public let connectionTimeout: TimeInterval
    public let readTimeout: TimeInterval
    /// Timeout in seconds for single-source evaluations. Batch evaluations use the same
    /// explicit evaluateTimeout or readTimeout, with no SDK cutoff when both are omitted.
    public let evaluateTimeout: TimeInterval
    internal let batchEvaluateTimeout: TimeInterval
    public let sessionId: String?

    public var serverUrl: URL {
        if let url = URL(string: serverUrlString) {
            return url
        }
        guard let defaultUrl = URL(string: ClientOptions.DEFAULT_URL) else {
            fatalError("Invalid default URL: \(ClientOptions.DEFAULT_URL)")
        }
        return defaultUrl
    }

    public init(serverUrl: URL? = nil, connectionTimeout: TimeInterval? = nil, readTimeout: TimeInterval? = nil,
                sessionId: String? = nil, evaluateTimeout: TimeInterval? = nil) {
        if let url = serverUrl {
            self.serverUrlString = url.absoluteString
        } else {
            self.serverUrlString = ClientOptions.DEFAULT_URL
        }

        self.connectionTimeout = connectionTimeout ?? 30
        self.readTimeout = readTimeout ?? 30
        let explicitEvaluateTimeout = evaluateTimeout ?? readTimeout
        self.evaluateTimeout = explicitEvaluateTimeout ?? 45 * 60
        self.batchEvaluateTimeout = explicitEvaluateTimeout ?? .greatestFiniteMagnitude
        self.sessionId = sessionId
    }
}
