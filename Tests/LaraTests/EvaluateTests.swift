import Foundation
import Testing
@testable import Lara

@Test
func evaluateEncodesSingleAndBatchSources() throws {
    let models = ["my_model": EvaluateSource.Model(translation: "Ciao"),
                  "myModel": EvaluateSource.Model(translation: "Salve")]
    var source = EvaluateSource(source: "Hello", sourceLanguage: "en", targetLanguage: "it", models: models)
    let single = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(source)) as? [String: Any])
    #expect(single["source_language"] as? String == "en")
    #expect(single["context_description"] == nil)
    #expect(single["adapt_to"] == nil)
    #expect(single["models"] == nil)
    #expect(single["reasoning_effort"] == nil)
    let translations = try #require(single["translations"] as? [String: [String: String]])
    #expect(translations["my_model"]?["translation"] == "Ciao")
    #expect(translations["myModel"]?["translation"] == "Salve")

    source.adaptTo = []
    source.contextDescription = ["Greeting"]
    let modern = EvaluateSource(source: "Hello", sourceLanguage: "en", targetLanguage: "it", translations: models)
    let batch = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode([source, modern])) as? [[String: Any]])
    #expect(batch.count == 2)
    for item in batch {
        #expect(item["models"] == nil)
        #expect(item["translations"] as? [String: [String: String]] == translations)
    }
    #expect(batch[0]["reasoning_effort"] == nil)
    #expect(batch[0]["adapt_to"] as? [String] == [])
    #expect(batch[0]["context_description"] as? [String] == ["Greeting"])
}

@Test
func evaluateDecodesPartialBatchRates() throws {
    let json = """
    {"results":[{"id":"1","source":"Hello","source_language":"en","target_language":"it","status":"completed",
    "translations":{"my_model":{"translation":"Ciao","verdict":"PASS"},"myModel":{"translation":"Salve","verdict":"UNKNOWN"}},
    "explanation":"Greeting"},{"id":"2","source":"Bye","source_language":"en","target_language":"it","status":"fail"}],
    "summary":{"winner":"my_model","winner_confidence":null,"total_sources":2,"completed_sources":1,"translations":{
    "my_model":{"pass_rate":1,"fail_rate":0,"unknown_rate":0,"margin_of_error":0,"confidence_interval":{"lower":1,"upper":1}},
    "myModel":{"pass_rate":0,"fail_rate":0,"unknown_rate":1,"margin_of_error":0,"confidence_interval":{"lower":0,"upper":0}}}}}
    """
    let batch = try APIJSONDecoder.decode(EvaluateBatchResponse.self, from: Data(json.utf8))
    #expect(batch.results[0].translations?["my_model"]?.verdict == .pass)
    #expect(batch.results[0].translations?["myModel"]?.verdict == .unknown)
    #expect(batch.results[1].translations == nil)
    #expect(batch.summary.totalSources == 2)
    #expect(batch.summary.completedSources == 1)
    #expect(batch.summary.translations["my_model"]?.passRate == 1)
    let rates = try #require(batch.summary.translations["myModel"])
    #expect(rates.passRate == 0)
    #expect(rates.failRate == 0)
    #expect(rates.unknownRate == 1)
    #expect(rates.marginOfError == 0)
    #expect(rates.confidenceInterval?.lower == 0)
    #expect(rates.confidenceInterval?.upper == 0)
    #expect(batch.summary.winner == "my_model")
    #expect(batch.summary.winnerConfidence == nil)

    let expected = try #require(JSONSerialization.jsonObject(with: Data(json.utf8)) as? NSDictionary)
    let encoded = try #require(JSONSerialization.jsonObject(with: EvaluateJSON.encode(batch)) as? NSDictionary)
    #expect(encoded == expected)
}

@Test
func evaluateDecodesAllFailedBatch() throws {
    let json = """
    {"results":[{"id":"1","source":"Hi","source_language":"en","target_language":"it","status":"fail"}],
    "summary":{"winner":null,"winner_confidence":null,"total_sources":1,"completed_sources":0,"translations":{
    "my_model":{"pass_rate":null,"fail_rate":null,"unknown_rate":null,"margin_of_error":null,"confidence_interval":null},
    "myModel":{"pass_rate":null,"fail_rate":null,"unknown_rate":null,"margin_of_error":null,"confidence_interval":null}}}}
    """
    let batch = try EvaluateJSON.decode(EvaluateBatchResponse.self, from: Data(json.utf8))
    #expect(batch.results[0].translations == nil)
    #expect(batch.summary.winner == nil)
    #expect(batch.summary.winnerConfidence == nil)
    #expect(batch.summary.completedSources == 0)
    #expect(batch.summary.translations.count == 2)
    for (_, rates) in batch.summary.translations {
        #expect(rates.passRate == nil)
        #expect(rates.failRate == nil)
        #expect(rates.unknownRate == nil)
        #expect(rates.marginOfError == nil)
        #expect(rates.confidenceInterval == nil)
    }

    let expected = try #require(JSONSerialization.jsonObject(with: Data(json.utf8)) as? NSDictionary)
    let encoded = try #require(JSONSerialization.jsonObject(with: EvaluateJSON.encode(batch)) as? NSDictionary)
    #expect(encoded == expected)
}

@Test
func evaluateRoundTripsSingleCandidateBatchWithoutComparisonFields() throws {
    let json = """
    {"results":[{"id":"1","source":"Hi","source_language":"en","target_language":"it","status":"fail"}],
    "summary":{"total_sources":1,"completed_sources":0,"translations":{
    "my_model":{"pass_rate":null,"fail_rate":null,"unknown_rate":null,"margin_of_error":null,"confidence_interval":null}}}}
    """
    let input = Data(json.utf8)
    let batch = try EvaluateJSON.decode(EvaluateBatchResponse.self, from: input)
    let expected = try #require(JSONSerialization.jsonObject(with: input) as? NSDictionary)
    let encoded = try #require(JSONSerialization.jsonObject(with: EvaluateJSON.encode(batch)) as? NSDictionary)
    #expect(encoded == expected)
}

@Test
func evaluateCodecPreservesLiteralKeysOutsideModelMaps() throws {
    let literals = ["~QQ==": "literal", "A": "plain", "~": "tilde"]
    let data = try EvaluateJSON.encode(literals)
    #expect(try JSONDecoder().decode([String: String].self, from: data) == literals)
    #expect(try EvaluateJSON.decode([String: String].self, from: data) == literals)

    // Only the outer map needs exact-key handling. Its values are ordinary dictionaries.
    let composed = "\u{E9}", decomposed = "e\u{301}"
    let models = EvaluateModels([("~QQ==", literals), ("A", literals), (composed, literals), (decomposed, literals)])
    let nested = try EvaluateJSON.encode([models])
    let maps = try #require(JSONSerialization.jsonObject(with: nested) as? [NSDictionary])
    #expect(maps[0].count == 4)
    #expect(maps[0].object(forKey: decomposed as NSString) as? [String: String] == literals)
    let decoded = try EvaluateJSON.decode([EvaluateModels<[String: String]>].self, from: nested)
    #expect(decoded[0].count == 4)
    #expect(decoded[0]["~QQ=="] == literals)
}

@Test
func evaluatePreservesExactNamesOnTheWire() throws {
    let composed = "\u{E9}", decomposed = "e\u{301}"
    let names = [composed, decomposed, "~w6k=", "0"]
    let source = EvaluateSource(source: composed, sourceLanguage: "en", targetLanguage: "it",
                                 modelEntries: names.enumerated().map { ($1, .init(translation: "T\($0)")) })
    let data = try EvaluateJSON.encode(source)
    let object = try #require(JSONSerialization.jsonObject(with: data) as? NSDictionary)
    let models = try #require(object["translations"] as? NSDictionary)
    #expect(models.count == names.count)
    for (i, name) in names.enumerated() {
        #expect((models.object(forKey: name as NSString) as? NSDictionary)?["translation"] as? String == "T\(i)")
    }

    let response = #"""
    {"results":[{"id":"1","source":"Hi","source_language":"en","target_language":"it","status":"completed",
    "translations":{"\u00e9":{"translation":"first","verdict":"PASS"},"e\u0301":{"translation":"second","verdict":"FAIL"}},
    "explanation":"first is accurate"}],
    "summary":{"total_sources":1,"completed_sources":1,"translations":{
    "\u00e9":{"pass_rate":1,"fail_rate":0,"unknown_rate":0},
    "e\u0301":{"pass_rate":0,"fail_rate":1,"unknown_rate":0}}}}
    """#
    let batch = try APIJSONDecoder.decode(EvaluateBatchResponse.self, from: Data(response.utf8))
    let results = try #require(batch.results[0].translations)
    #expect(results.count == 2)
    #expect(results[composed]?.verdict == .pass)
    #expect(results[decomposed]?.verdict == .fail)
    #expect(batch.summary.translations.count == 2)
    #expect(batch.summary.translations[composed]?.passRate == 1)
    #expect(batch.summary.translations[decomposed]?.failRate == 1)
    let encodedMap = try #require(JSONSerialization.jsonObject(with: EvaluateJSON.encode(results)) as? NSDictionary)
    #expect(encodedMap.count == 2)
    #expect((encodedMap.object(forKey: decomposed as NSString) as? NSDictionary)?["translation"] as? String == "second")
}

// Echo the request timeout and submitted candidates through the public evaluate methods.
private final class EvaluateURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "evaluate.test.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        do {
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/v2/evaluate")
            var body = request.httpBody ?? Data()
            if let stream = request.httpBodyStream {
                stream.open()
                defer { stream.close() }
                var buffer = [UInt8](repeating: 0, count: 4096)
                while true {
                    let n = stream.read(&buffer, maxLength: buffer.count)
                    if n < 0 { throw stream.streamError ?? URLError(.cannotDecodeRawData) }
                    if n == 0 { break }
                    body.append(contentsOf: buffer.prefix(n))
                }
            }
            let object = try JSONSerialization.jsonObject(with: body)
            let batch = object as? NSArray
            guard let source = (batch?.firstObject ?? object) as? NSDictionary,
                  let input = source["translations"] as? NSDictionary else { throw URLError(.cannotDecodeRawData) }

            let models = NSMutableDictionary()
            let rates = NSMutableDictionary()
            for (key, value) in input {
                guard let name = key as? NSString, let candidate = value as? NSDictionary,
                      let translation = candidate["translation"] as? String else { throw URLError(.cannotDecodeRawData) }
                models.setObject(["translation": translation, "verdict": "PASS"], forKey: name)
                rates.setObject(["pass_rate": 1, "fail_rate": 0, "unknown_rate": 0], forKey: name)
            }
            let result: [String: Any] = ["id": "1", "source": "Hi", "source_language": "en", "target_language": "it",
                                         "status": "completed", "translations": models, "explanation": String(request.timeoutInterval)]
            var response: [String: Any] = ["results": [result]]
            if batch != nil {
                response["summary"] = ["total_sources": 1, "completed_sources": 1, "translations": rates] as [String: Any]
            }
            let data = try JSONSerialization.data(withJSONObject: response)
            let http = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
}

@Test
func evaluateRequestsHonorTimeoutsAndRoundTripExactNames() async throws {
    #expect(URLProtocol.registerClass(EvaluateURLProtocol.self))
    defer { URLProtocol.unregisterClass(EvaluateURLProtocol.self) }
    let url = URL(string: "https://evaluate.test.invalid")!
    let a = "\u{E9}", b = "e\u{301}"
    let source = EvaluateSource(source: "Hi", sourceLanguage: "en", targetLanguage: "it",
                                 modelEntries: [(a, .init(translation: "Ciao")), (b, .init(translation: "Salve"))])
    let payload = Data(#"{"exp":4102444800}"#.utf8).base64EncodedString()
    let token = AuthToken(token: "e30.\(payload).test", refreshToken: "")
    let cases: [(ClientOptions, TimeInterval, TimeInterval)] = [
        (.init(serverUrl: url), 2700, .greatestFiniteMagnitude),
        (.init(serverUrl: url, connectionTimeout: 7), 2700, .greatestFiniteMagnitude),
        (.init(serverUrl: url, readTimeout: 30), 30, 30),
        (.init(serverUrl: url, connectionTimeout: 7, readTimeout: 3600), 3600, 3600),
        (.init(serverUrl: url, evaluateTimeout: 2700), 2700, 2700),
        (.init(serverUrl: url, readTimeout: 30, evaluateTimeout: 4200), 4200, 4200)
    ]
    for (options, singleTimeout, batchTimeout) in cases {
        let translator = Translator(authToken: token, clientOptions: options)
        let single = try await translator.evaluate(source: source)
        let batch = try await translator.evaluate(sources: [source], reasoningEffort: .medium)
        #expect(single.results[0].explanation == String(singleTimeout))
        #expect(batch.results[0].explanation == String(batchTimeout))
        for result in [single.results[0], batch.results[0]] {
            #expect(result.translations?.count == 2)
            #expect(result.translations?[a]?.translation == "Ciao")
            #expect(result.translations?[b]?.translation == "Salve")
        }
        #expect(batch.summary.translations.count == 2)
    }
}
