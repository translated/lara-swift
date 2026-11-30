# Lara Swift SDK

[![Swift Version](https://img.shields.io/badge/swift-5.5+-blue.svg)](https://swift.org)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

This SDK empowers you to build your own branded translation AI leveraging our translation fine-tuned language model.

All major translation features are accessible, making it easy to integrate and customize for your needs.

## 🌍 **Features:**
- **Text Translation**: Single strings, multiple strings, and complex text blocks
- **Document Translation**: Word, PDF, and other document formats with status monitoring
- **Image Translation**: Translate images or text within images
- **Audio Translation**: MP3, WAV, and other audio formats with status monitoring
- **Translation Memory**: Store and reuse translations for consistency
- **Glossaries**: Enforce terminology standards across translations
- **Styleguides**: Apply custom translation style rules with detailed change reasoning
- **Language Detection**: Automatic source language identification
- **Profanity Detection & Handling**: Detect profanities in source and/or target text, and hide or avoid them in translation
- **Advanced Options**: Translation instructions and more

## 📚 Documentation

Lara's SDK full documentation is available at [https://developers.laratranslate.com/](https://developers.laratranslate.com/)

## 🚀 Quick Start

### Installation

Add the dependency to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/translated/lara-swift.git", from: "1.0.0")
]
```

### Basic Usage

```swift
import Lara

// Set your credentials using environment variables (recommended)
let credentials = Credentials(
    accessKeyId: ProcessInfo.processInfo.environment["LARA_ACCESS_KEY_ID"]!,
    accessKeySecret: ProcessInfo.processInfo.environment["LARA_ACCESS_KEY_SECRET"]!
)

// Create translator instance
let lara = Translator(credentials: credentials)

// Simple text translation
let translation = try await lara.translate(text: "Hello, world!", source: "en", target: "fr")
if let translations = try? translation.translation.getTranslations() {
    print("Translation: \(translations.first ?? "No translation")")
    // Output: Translation: Bonjour, le monde !
}
```

## 📖 Examples

The `examples/` directory contains comprehensive examples for all SDK features.

**All examples use environment variables for credentials, so set them first:**
```bash
export LARA_ACCESS_KEY_ID="your-access-key-id"
export LARA_ACCESS_KEY_SECRET="your-access-key-secret"
```

### Text Translation
- **[text_translation.swift](examples/text_translation.swift)** - Complete text translation examples
  - Single string translation
  - Multiple strings translation
  - Translation with instructions
  - TextBlocks translation (mixed translatable/non-translatable content)
  - Auto-detect source language
  - Advanced translation options
  - Profanity detection and handling
  - Translation with styleguides
  - Get available languages
  - Language Detection

```bash
cd examples
swift run text_translation.swift
```

### Document Translation
- **[document_translation.swift](examples/document_translation.swift)** - Document translation examples
  - Basic document translation
  - Advanced options with memories and glossaries
  - Step-by-step translation with status monitoring
  - Document translation with a styleguide and its change report

```bash
cd examples
swift run document_translation.swift
```

### Image Translation
- **[image_translation.swift](examples/image_translation.swift)** - Complete image translation examples
  - Basic image translation with text overlay
  - Advanced options with memories, glossaries, and inpainting
  - Extract and translate text from images

```bash
cd examples
swift run image_translation.swift
```

### Audio Translation
- **[audio_translation.swift](examples/audio_translation.swift)** - Audio translation examples
  - Basic audio translation
  - Advanced options with memories and glossaries
  - Step-by-step translation with status monitoring

```bash
cd examples
swift run audio_translation.swift
```

### Translation Memory Management
- **[memories_management.swift](examples/memories_management.swift)** - Memory management examples
  - Create, list, update, delete memories
  - Add individual translations
  - Multiple memory operations
  - TMX file import with progress monitoring
  - Translation deletion
  - Translation with TUID and context
  - Async TMX import with callback URL
  - Async memory export with callback URL

```bash
cd examples
swift run memories_management.swift
```

### Glossary Management
- **[glossaries_management.swift](examples/glossaries_management.swift)** - Glossary management examples
  - Create, list, update, delete glossaries
  - Individual term management (add/remove terms)
  - CSV import with status monitoring
  - Glossary export and async export
  - Glossary terms count
  - Import status checking

```bash
cd examples
swift run glossaries_management.swift
```

## 🔧 API Reference

### Core Components

### 🔐 Authentication

The SDK supports authentication via access key and secret:

```swift
import Lara

let credentials = Credentials(accessKeyId: "your-access-key-id", accessKeySecret: "your-access-key-secret")
let lara = Translator(credentials: credentials)
```

**Environment Variables (Recommended):**
```bash
export LARA_ACCESS_KEY_ID="your-access-key-id"
export LARA_ACCESS_KEY_SECRET="your-access-key-secret"
```

```swift
import Lara

let credentials = Credentials(
    accessKeyId: ProcessInfo.processInfo.environment["LARA_ACCESS_KEY_ID"]!,
    accessKeySecret: ProcessInfo.processInfo.environment["LARA_ACCESS_KEY_SECRET"]!
)
```

### 🌍 Translator

```swift
// Create translator with credentials
let lara = Translator(credentials: credentials)
```

#### Text Translation

```swift
// Basic translation
let translation = try await lara.translate(text: "Hello", source: "en", target: "fr")

// Multiple strings
let texts = ["Hello", "World"]
let translations = try await lara.translate(text: texts, source: "en", target: "fr")

// TextBlocks (mixed translatable/non-translatable content)
let textBlocks = [
    TextBlock(text: "Translatable text", translatable: true),
    TextBlock(text: "<br>", translatable: false),  // Non-translatable HTML
    TextBlock(text: "More translatable text", translatable: true)
]
let textBlockTranslations = try await lara.translate(text: textBlocks, source: "en", target: "fr")

// With advanced options
let options = TranslateOptions(
    instructions: ["Formal tone"],
    adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual memory IDs
    glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual glossary IDs
    style: .fluid,
    timeoutMs: 10000
)

let advancedTranslation = try await lara.translate(text: "Hello", source: "en", target: "fr", options: options)
```

#### Reasoning Effort

Set `reasoningEffort` to `low`, `medium`, or `high` to control translation reasoning effort.
Reasoning must be enabled. Omit the option to use the server default; the API
validates the combination.

```swift
let options = TranslateOptions(reasoning: true, reasoningEffort: .high)
let result = try await lara.translate(
    text: "Hello", source: "en-US", target: "it-IT", options: options
)
```

#### Text Translation with Image Context

Pass `imageContext` to use an image as visual context for translating text, with reasoning enabled:

```swift
var options = TranslateOptions(
    reasoning: true,
    imageContext: .single(ImageContext(url: "https://example.com/storefront.png"))
)
let result = try await lara.translate(text: "Open", source: "en-US", target: "it-IT", options: options)
print(try result.translation.getTranslation() ?? "")

for warning in result.warnings?.reasoning?.warnings ?? [] {
    print(warning.code, warning.message)
}
```

You can also supply a single-element array or an inline image:

```swift
let encoded = try Data(contentsOf: URL(fileURLWithPath: "storefront.png")).base64EncodedString()
options.imageContext = .multiple([ImageContext(url: "data:image/png;base64,\(encoded)")])
```

The API accepts at most one image: an HTTPS URL or a base64 PNG, JPEG or WebP data
URL. Inline images must match their declared MIME type and contain at most 5 MiB
of decoded data; the serialized request body is limited to 16 MiB. Omitting
`imageContext` or passing `.multiple([])` preserves text-only behavior. Validation is performed
by the API, which returns 400 for invalid input and 413 for size violations.

If the image cannot be used, the server may retry the entire request with reasoning
without images. The result then includes an `image_context_unavailable` warning
under `warnings.reasoning.warnings` in the API response, exposed by the typed warning
models shown above. `warnings.reasoning.applied` is `true` when reasoning succeeds
without images, or `false` (with an error containing `statusCode` and `message`) when
the server falls back to standard translation. Reference retrieval and prosa failures
are available under `warnings.references` and `warnings.prosa`.

#### Quality Estimation

Use `qualityEstimation()` to score how well a translation matches its source. Pass a single sentence/translation pair to get a single result, or two parallel arrays to get one result per pair.

```swift
// Single pair
let single = try await lara.qualityEstimation(
    source: "en-US",
    target: "it-IT",
    sentence: "Hello, how are you today?",
    translation: "Ciao, come stai oggi?"
)
print(single.score) // e.g. 0.768

// Batch
let batch = try await lara.qualityEstimation(
    source: "en-US",
    target: "it-IT",
    sentence: ["Good morning.", "The weather is nice."],
    translation: ["Buongiorno.", "Il tempo è bello."]
)
print(batch.map(\.score)) // e.g. [0.751, 0.713]
```

### 📖 Document Translation
#### Simple document translation
```swift
import Foundation

// Replace with your actual file path
let fileURL = URL(fileURLWithPath: "/path/to/your/document.txt")
let fileData = try Data(contentsOf: fileURL)

let translatedData = try await lara.documents.translate(
    data: fileData,
    filename: "document.txt",
    source: "en",
    target: "fr"
)

// With options
let options = DocumentTranslateOptions(
    adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual memory IDs
    glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual glossary IDs
    style: .fluid
)

let translatedDataWithOptions = try await lara.documents.translate(
    data: fileData,
    filename: "document.txt",
    source: "en",
    target: "fr",
    options: options
)
```

### Document translation with status monitoring
#### Document upload
```swift
//Optional: upload options
let uploadOptions = DocumentUploadOptions(
    adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual memory IDs
    glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual glossary IDs
    noTrace: true,
    style: .fluid
)

let document = try await lara.documents.upload(
    data: fileData,
    filename: "document.txt",
    source: "en",
    target: "fr",
    options: uploadOptions
)
```
#### Document translation status monitoring
```swift
let status = try await lara.documents.status(id: documentId)
```
#### Download translated document
```swift
let downloadedData = try await lara.documents.download(id: documentId)
```

#### Document styleguides

Pass a styleguide ID when uploading or translating a document. The optional explanation language controls the language used to describe edits. To try this with the document translation example, set `LARA_STYLEGUIDE_ID` to your styleguide ID.

```swift
let options = DocumentUploadOptions(styleguideId: styleguideId, styleguideExplanationLanguage: "en")
let document = try await lara.documents.upload(
    data: Data(contentsOf: URL(fileURLWithPath: "hello.txt")),
    filename: "hello.txt", source: "en", target: "it", options: options
)
```

Once the document is translated, use the report method with just the document ID to retrieve changes by segment index. Enable verbose mode to include available memory and glossary matches for each translation block.

```swift
let report = try await lara.documents.getStyleguideReport(id: document.id, verbose: true)
for segment in report.values {
    for change in segment.styleguideResults?.changes ?? [] {
        print("\(change.originalTranslation) -> \(change.refinedTranslation) (\(change.explanation))")
    }
}
```

### 🖼️ Image Translation
```swift
import Foundation

// Load image data
let imageURL = URL(fileURLWithPath: "/path/to/your/image.jpg")
let imageData = try Data(contentsOf: imageURL)

// Create MultipartFile
let file = MultipartFile(filename: "image.jpg", data: imageData)

// Basic image translation
let translatedImageData = try await lara.images.translate(
    file: file,
    source: "en",
    target: "fr",
    options: ImageTranslationOptions(model: .overlay)
)

// Extract and translate text from image
let textResults = try await lara.images.translateText(
    file: file,
    source: "en",
    target: "fr",
    options: ImageTextTranslationOptions(
        adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"], // Memory IDs
        glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"] // Glossary IDs
    )
)
```

Request layout independently of verbose match details, then render the supplied translations:

```swift
let result = try await lara.images.translateText(
    file: file, source: "en", target: "fr",
    options: ImageTextTranslationOptions(includeLayout: true)
)
var paragraphs = result.paragraphs
if let paragraph = paragraphs.first {
    paragraphs[0] = ImageParagraph(
        text: paragraph.text, translation: "Bonjour !",
        bbox: paragraph.bbox, linesBboxes: paragraph.linesBboxes,
        textInfo: paragraph.textInfo, alignment: paragraph.alignment
    )
}
let rendered = try await lara.images.renderTranslated(
    file: file, source: result.sourceLanguage, target: "fr", paragraphs: paragraphs,
    model: .overlay
)
try rendered.write(to: URL(fileURLWithPath: "rendered.png"))
```

When `includeLayout` is `true`, every paragraph contains complete layout metadata and can be passed
directly to a classic rendering model. The properties remain optional because `ImageParagraph` also
represents text-only responses when layout is not requested. Rendering uses the supplied translations
without translating again and defaults to `.generativeFast`. Pass `model` and `noTrace` to configure rendering.
`.overlay` and `.inpainting` require `bbox`, `linesBboxes`, `textInfo`, and `alignment` on every paragraph;
generative models accept text-only paragraphs or complete layout. Memory and glossary matches are
omitted from rendering requests. Both `file:` and `imageData:filename:` overloads are available.


### 🔊 Audio Translation
#### Simple audio translation
```swift
import Foundation

// Replace with your actual file path
let fileURL = URL(fileURLWithPath: "/path/to/your/audio.mp3")
let fileData = try Data(contentsOf: fileURL)

let translatedData = try await lara.audio.translate(
    data: fileData,
    filename: "audio.mp3",
    source: "en",
    target: "fr"
)

// With options
let options = AudioUploadOptions(
    adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual memory IDs
    glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual glossary IDs
    style: .fluid
)

let translatedDataWithOptions = try await lara.audio.translate(
    data: fileData,
    filename: "audio.mp3",
    source: "en",
    target: "fr",
    options: options
)
```

### 🔊 Audio Translation with Status Monitoring
#### Audio upload
```swift
//Optional: upload options
let uploadOptions = AudioUploadOptions(
    adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual memory IDs
    glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"],  // Replace with actual glossary IDs
    noTrace: true,
    style: .fluid
)

let audio = try await lara.audio.upload(
    data: fileData,
    filename: "audio.mp3",
    source: "en",
    target: "fr",
    options: uploadOptions
)
```
#### Audio translation status monitoring
```swift
let status = try await lara.audio.status(id: audioId)
```
#### Download translated audio
```swift
let downloadedData = try await lara.audio.download(id: audioId)
```

### 🧠 Memory Management

```swift
// Create memory
let memory = try await lara.memories.create(name: "MyMemory")

// Create memory with external ID (MyMemory integration)
let memoryWithExternalId = try await lara.memories.create(name: "Memory from MyMemory", externalId: "aabb1122")

// listPaginated(options:) supports optional name filtering and pagination.
// Without options (or with empty options), it returns all memories without pagination.
// Providing search, page, or size enables pagination.
let memoryCollection = try await lara.memories.listPaginated()
let memories = memoryCollection.items
let memoryTotal = memoryCollection.total

// Providing page or size enables pagination (page starts at 1; size: 1–200).
// The missing parameter defaults to page 1 or size 20.
let memoryPage = try await lara.memories.listPaginated(
    options: ResourceQueryOptions(page: 2, size: 50)
)
let memoryDefaultSize = try await lara.memories.listPaginated(
    options: ResourceQueryOptions(page: 2) // Page 2, 20 per page
)
let memoryFirstPage = try await lara.memories.listPaginated(
    options: ResourceQueryOptions(size: 50) // Page 1, 50 per page
)

// Pass search to filter by displayed name (case- and accent-insensitive).
// It matches substrings and preserves spaces.
// Combine search with page and size to paginate matching results.
// If omitted, page defaults to 1 and size to 20.
let memorySearch = try await lara.memories.listPaginated(
    options: ResourceQueryOptions(search: "Marketing", page: 2, size: 50)
)

// list() is deprecated; use listPaginated(options:) instead. list() still returns an array.

// Important: To update/overwrite a translation unit you must provide a tuid. Calls without a tuid always create a new unit and will not update existing entries.
// Add translation to single memory
let memoryImport = try await lara.memories.addTranslation(
    id: "mem_1A2b3C4d5E6f7G8h9I0jKl",
    source: "en",
    target: "fr",
    sentence: "Hello",
    translation: "Bonjour",
    tuid: "greeting_001"
)

// Add translation to multiple memories
let memoryIds = ["mem_1A2b3C4d5E6f7G8h9I0jKl", "mem_2XyZ9AbC8dEf7GhI6jKlMn"]
let bulkMemoryImport = try await lara.memories.addTranslation(
    ids: memoryIds,
    source: "en",
    target: "fr",
    sentence: "Hello",
    translation: "Bonjour",
    tuid: "greeting_002"
)

// Add with context
let memoryImportWithContext = try await lara.memories.addTranslation(
    id: "mem_1A2b3C4d5E6f7G8h9I0jKl",
    source: "en",
    target: "fr",
    sentence: "Hello",
    translation: "Bonjour",
    tuid: "tuid",
    sentenceBefore: "sentenceBefore",
    sentenceAfter: "sentenceAfter"
)

// TMX import from file URL
let tmxFileURL = URL(fileURLWithPath: "/path/to/your/memory.tmx")
let tmxData = try Data(contentsOf: tmxFileURL)
let tmxImport = try await lara.memories.importTmx(id: "mem_1A2b3C4d5E6f7G8h9I0jKl", tmx: tmxData)

// Wait for import completion (timeout in SECONDS)
let completedImport = try await lara.memories.waitForImport(tmxImport, maxWaitTime: 300)  // 5 minutes

// Delete translation
// Important: if you omit tuid, all entries that match the provided fields will be removed
let deleteResult = try await lara.memories.deleteTranslation(
    id: "mem_1A2b3C4d5E6f7G8h9I0jKl",
    source: "en",
    target: "fr",
    sentence: "Hello",
    translation: "Bonjour",
    tuid: "greeting_001"
)

// TMX import with callback URL (async notification when import completes)
let tmxData = try Data(contentsOf: URL(fileURLWithPath: "/path/to/memory.tmx"))
let tmxImportWithCallback = try await lara.memories.importTmx(
    id: "mem_1A2b3C4d5E6f7G8h9I0jKl",
    tmx: tmxData,
    callbackUrl: "https://your-service.example.com/memory-import-callback"
)

// Async memory export
let exportResult = try await lara.memories.exportAsync(
    id: "mem_1A2b3C4d5E6f7G8h9I0jKl",
    format: "tmx",
    callbackUrl: "https://your-service.example.com/memory-export-callback"
)

// Share with the account or a group; shares can be renamed, listed, and revoked
_ = try await lara.memories.addAccountShare(id: memory.id, name: "Team memory")
_ = try await lara.memories.renameAccountShare(id: memory.id, name: "Company memory")
_ = try await lara.memories.addGroupShare(id: memory.id, groupId: "grp_1A2b3C4d5E6f7G8h9I0jKl", name: "Marketing memory")
let shares = try await lara.memories.getShares(id: memory.id)
_ = try await lara.memories.revokeGroupShare(id: memory.id, groupId: "grp_1A2b3C4d5E6f7G8h9I0jKl")
_ = try await lara.memories.revokeAccountShare(id: memory.id)
```

### 📚 Glossary Management

```swift
// Create glossary
let glossary = try await lara.glossaries.create(name: "MyGlossary")

// listPaginated(options:) supports optional name filtering and pagination.
// Without options (or with empty options), it returns all glossaries without pagination.
// Providing search, page, or size enables pagination.
let glossaryCollection = try await lara.glossaries.listPaginated()
let glossaries = glossaryCollection.items
let glossaryTotal = glossaryCollection.total

// Providing page or size enables pagination (page starts at 1; size: 1–200).
// The missing parameter defaults to page 1 or size 20.
let glossaryPage = try await lara.glossaries.listPaginated(
    options: ResourceQueryOptions(page: 2, size: 50)
)
let glossaryDefaultSize = try await lara.glossaries.listPaginated(
    options: ResourceQueryOptions(page: 2) // Page 2, 20 per page
)
let glossaryFirstPage = try await lara.glossaries.listPaginated(
    options: ResourceQueryOptions(size: 50) // Page 1, 50 per page
)

// Pass search to filter by displayed name (case- and accent-insensitive).
// It matches substrings and preserves spaces.
// Combine search with page and size to paginate matching results.
// If omitted, page defaults to 1 and size to 20.
let glossarySearch = try await lara.glossaries.listPaginated(
    options: ResourceQueryOptions(search: "Marketing", page: 2, size: 50)
)

// list() is deprecated; use listPaginated(options:) instead. list() still returns an array.

// Import a glossary file (use contentType: .tbx for TBX files)
let glossaryFileURL = URL(fileURLWithPath: "/path/to/your/glossary.csv")
let glossaryData = try Data(contentsOf: glossaryFileURL)
let glossaryImport = try await lara.glossaries.importFile(
    id: "gls_1A2b3C4d5E6f7G8h9I0jKl",
    file: glossaryData,
    contentType: .csvTableUni
)

// Options are independent: contentType defaults to .csvTableUni.
// try await lara.glossaries.importFile(id: glossary.id, file: glossaryData, callbackUrl: callbackUrl)

// Add (or replace) individual terms to glossary
let terms = [
    ["language": "fr-FR", "value": "Bonjour"],
    ["language": "es-ES", "value": "Hola"]
]
_ = try await lara.glossaries.addOrReplaceEntry(glossaryId: "gls_1A2b3C4d5E6f7G8h9I0jKl", terms: terms, guid: nil)

// Remove a specific term from glossary
let termToRemove = ["language": "fr-FR", "value": "Bonjour"]
_ = try await lara.glossaries.deleteEntry(glossaryId: "gls_1A2b3C4d5E6f7G8h9I0jKl", term: termToRemove, guid: nil)

// Check import status
let importStatus = try await lara.glossaries.getImportStatus(id: "gls_1A2b3C4d5E6f7G8h9I0jKl")

// Wait for import completion
let completedGlossaryImport = try await lara.glossaries.waitForImport(glossaryImport, maxWaitTime: 300)  // 5 minutes

// Export glossary
let csvExport = try await lara.glossaries.export(id: "gls_1A2b3C4d5E6f7G8h9I0jKl", contentType: .csvTableUni, source: "en")

// Async glossary export — returns a jobId; the result is delivered to your callback URL when ready
let exportJob = try await lara.glossaries.exportAsync(
    id: "gls_1A2b3C4d5E6f7G8h9I0jKl",
    callbackUrl: "https://your-server.example.com/lara/export-callback",
    contentType: .csvTableUni,
    source: "en-US"
)

// Get glossary terms count
let termCounts = try await lara.glossaries.counts(id: "gls_1A2b3C4d5E6f7G8h9I0jKl")

// Glossaries support the same account and group sharing workflow
_ = try await lara.glossaries.addAccountShare(id: glossary.id, name: "Team glossary")
let glossaryShares = try await lara.glossaries.getShares(id: glossary.id)
_ = try await lara.glossaries.revokeAccountShare(id: glossary.id)
```

### 🎨 Styleguides

Styleguides let you apply custom translation style rules. They can be created, listed, retrieved, updated, and deleted through the SDK.

```swift
// listPaginated(options:) supports optional name filtering and pagination.
// Without options (or with empty options), it returns all styleguides without pagination.
// Providing search, page, or size enables pagination.
let styleguideCollection = try await lara.styleguides.listPaginated()
let styleguides = styleguideCollection.items
let styleguideTotal = styleguideCollection.total

// Providing page or size enables pagination (page starts at 1; size: 1–200).
// The missing parameter defaults to page 1 or size 20.
let styleguidePage = try await lara.styleguides.listPaginated(
    options: ResourceQueryOptions(page: 2, size: 50)
)
let styleguideDefaultSize = try await lara.styleguides.listPaginated(
    options: ResourceQueryOptions(page: 2) // Page 2, 20 per page
)
let styleguideFirstPage = try await lara.styleguides.listPaginated(
    options: ResourceQueryOptions(size: 50) // Page 1, 50 per page
)

// Pass search to filter by displayed name (case- and accent-insensitive).
// It matches substrings and preserves spaces.
// Combine search with page and size to paginate matching results.
// If omitted, page defaults to 1 and size to 20.
let styleguideSearch = try await lara.styleguides.listPaginated(
    options: ResourceQueryOptions(search: "Marketing", page: 2, size: 50)
)

// list() is deprecated; use listPaginated(options:) instead. list() still returns an array.

// Get a specific styleguide by ID
let styleguide = try await lara.styleguides.get(id: "stg_1A2b3C4d5E6f7G8h9I0jKl")

// Create a styleguide
let created = try await lara.styleguides.create(
    name: "MyStyleguide",
    content: "Use a formal tone. Prefer British English spelling."
)

// Update name and/or content (omit parameters you don't want to change)
let updated = try await lara.styleguides.update(id: created.id, name: "RenamedStyleguide")
let contentUpdated = try await lara.styleguides.update(id: created.id, content: "Use a casual tone.")

// Share a styleguide and inspect visible account, group, and user shares
_ = try await lara.styleguides.addGroupShare(id: created.id, groupId: "grp_1A2b3C4d5E6f7G8h9I0jKl", name: "Marketing styleguide")
let styleguideShares = try await lara.styleguides.getShares(id: created.id)

// Delete a styleguide
let deleted = try await lara.styleguides.delete(id: created.id)
```

#### Translate with a styleguide

```swift
let options = TranslateOptions(styleguideId: "stg_1A2b3C4d5E6f7G8h9I0jKl")  // Replace with actual styleguide ID

let result = try await lara.translate(text: "Hello, world!", source: "en-US", target: "it-IT", options: options)
```

#### Styleguide reasoning

Enable reasoning to see what the styleguide changed and why:

```swift
let options = TranslateOptions(
    styleguideId: "stg_1A2b3C4d5E6f7G8h9I0jKl",
    styleguideReasoning: true,
    styleguideExplanationLanguage: "en-US"
)

let result = try await lara.translate(text: "Hello, world!", source: "en-US", target: "it-IT", options: options)

if let sgResults = result.styleguideResults {
    if let origTranslation = try? sgResults.originalTranslation.getTranslation() {
        print("Original translation: \(origTranslation)")
    }

    for change in sgResults.changes {
        print("Before: \(change.originalTranslation)")
        print("After:  \(change.refinedTranslation)")
        print("Why:    \(change.explanation)")
    }
}
```

### Translation Options

```swift
let options = TranslateOptions(
    adaptTo: ["mem_1A2b3C4d5E6f7G8h9I0jKl"],              // Memory IDs to adapt to
    glossaries: ["gls_1A2b3C4d5E6f7G8h9I0jKl"],           // Glossary IDs to use
    instructions: ["instruction"],                        // Translation instructions
    style: .fluid,                                        // Translation style (.fluid, .faithful, .creative)
    contentType: "text/plain",                            // Content type (text/plain, text/html, etc.)
    timeoutMs: 10000,                                     // Request timeout in milliseconds
    noTrace: false,                                       // Disable request tracing
    verbose: false,                                       // Enable verbose response
    profanitiesDetect: .target,                           // Detect profanities in: .target or .sourceTarget
    profanitiesHandling: .detect                          // How to handle profanities: .detect, .hide, or .avoid
    styleguideId: "stg_id",                               // Styleguide ID to apply
    styleguideReasoning: true,                            // Enable styleguide change reasoning
    styleguideExplanationLanguage: "en-US",               // Language for change explanations
    strictLanguages: nil                                  // If true, require support for exact source and target
                                                          // language variants (e.g. en-AU); otherwise, base
                                                          // language support (e.g. en) is sufficient.
)
```

### 🚫 Profanity Detection and Handling

Use `profanitiesDetect` and `profanitiesHandling` together to control how profanities are detected and handled.

- `.target` — detect profanities in the translated text only
- `.sourceTarget` — detect in both source and target text
- `.detect` — report profanities without modifying the translation
- `.hide` — replace detected profanities with asterisks (default when detect is set)
- `.avoid` — instruct the model not to generate profanities

```swift
let options = TranslateOptions(
    profanitiesDetect: .sourceTarget,
    profanitiesHandling: .detect
)
let result = try await lara.translate(text: "Don't be such a tool.", source: "en-US", target: "it-IT", options: options)

let profanities = result.profanities
// profanities?.target — detection result for the translated text
// profanities?.source — detection result for the source text (only with .sourceTarget)
```

### Language Codes

The SDK supports full language codes (e.g., `en-US`, `fr-FR`, `es-ES`) as well as simple codes (e.g., `en`, `fr`, `es`):

```swift
// Full language codes (recommended)
let translation = try await lara.translate(text: "Hello", source: "en-US", target: "fr-FR")

// Simple language codes
let translation2 = try await lara.translate(text: "Hello", source: "en", target: "fr")
```

### 🌐 Supported Languages

The SDK supports all languages available in the Lara API. Use the `getLanguages()` method to get the current list:

```swift
let languages = try await lara.getLanguages()
print("Supported languages: \(languages.joined(separator: ", "))")
```

### Asset permissions

Memories, glossaries, styleguides, and their share entries expose `permissionMask` from the API's `permission_mask` field. Masks use read (`r`), write (`w`), export (`e`), and share (`s`) positions; `-` means absent. Supported masks are `r---`, `rw--`, `r-e-`, `r--s`, `rwe-`, `rw-s`, `r-es`, and `rwes`.

On memory, glossary, and styleguide resources, `permissionMask` is optional and is `nil` when omitted by the API, including POST, PUT, and DELETE resource responses. GET list and detail responses report the combined effective mask from the caller's applicable shares. Resources embedded in GET `/shares` responses report the selected share's stored mask; individual share entries report their own required stored mask.

The legacy `permissions` field and its read/write compatibility API have been removed. Use `permissionMask` to inspect the read, write, export, and share bits. Share-entry masks are required, matching the service contract. Resource masks remain optional.

## ⚙️ Configuration

### Error Handling

The SDK provides detailed error information:

```swift
do {
    let translation = try await lara.translate(text: "Hello", source: "en", target: "fr")
    if let translations = try? translation.translation.getTranslations() {
        print("Translation: \(translations.first ?? "No translation")")
    }
} catch let error as NSError where error.domain == "LaraApiError" {
    print("API Error [\(error.code)]: \(error.localizedDescription)")
    print("Error type: \(error.userInfo["type"] ?? "Unknown")")
} catch {
    print("SDK Error: \(error.localizedDescription)")
}
```

## 📋 Requirements

- Swift 5.5 or higher
- iOS 15.0+, macOS 10.15+, or other supported platforms
- Valid Lara API credentials

## 🧪 Testing

Run the examples to test your setup.

```bash
# All examples use environment variables for credentials, so set them first:
export LARA_ACCESS_KEY_ID="your-access-key-id"
export LARA_ACCESS_KEY_SECRET="your-access-key-secret"
```

```bash
# Run basic text translation example
cd examples
swift run text_translation.swift
```

## 🏗️ Building from Source

```bash
# Clone the repository
git clone https://github.com/translated/lara-swift.git
cd lara-swift

# Build with Swift Package Manager
swift build
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

Happy translating! 🌍✨
