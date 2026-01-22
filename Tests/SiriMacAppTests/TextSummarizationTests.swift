import XCTest
@testable import SiriMacApp

final class TextSummarizationTests: XCTestCase {
    
    var summarizationManager: TextSummarizationManager!
    
    override func setUp() async throws {
        try await super.setUp()
        summarizationManager = await TextSummarizationManager.shared
        await MainActor.run { TextSummarizationTests.clearAllDataStatic() }
    }
    
    override func tearDown() async throws {
        await MainActor.run { TextSummarizationTests.clearAllDataStatic() }
        try await super.tearDown()
    }
    
    @MainActor
    static func clearAllDataStatic() {
        let summarizationManager = TextSummarizationManager.shared
        summarizationManager.clearAllSummaries()
    }
    
    // MARK: - Extractive Summarization Tests
    
    @MainActor
    func testExtractiveSummarization_ShouldExtractKeySentences() {
        // Given
        let longText = """
        Artificial intelligence is transforming the way we work and live. Machine learning algorithms can now process vast amounts of data to identify patterns and make predictions. Natural language processing enables computers to understand and generate human language. Computer vision allows machines to interpret visual information from images and videos. These technologies are being applied across various industries including healthcare, finance, and transportation.
        """
        
        // When
        let summary = summarizationManager.extractiveSummarize(text: longText, maxSentences: 2)
        
        // Then
        XCTAssertNotNil(summary)
        XCTAssertTrue(summary!.count < longText.count)
        XCTAssertTrue(summary!.contains("Artificial intelligence"))
        XCTAssertTrue(summary!.contains("Machine learning"))
    }
    
    @MainActor
    func testExtractiveSummarization_ShouldRespectMaxLength() {
        // Given
        let text = "This is sentence one. This is sentence two. This is sentence three. This is sentence four."
        
        // When
        let summary = summarizationManager.extractiveSummarize(text: text, maxSentences: 2)
        
        // Then
        XCTAssertNotNil(summary)
        let sentences = summary!.components(separatedBy: ". ").filter { !$0.isEmpty }
        XCTAssertLessThanOrEqual(sentences.count, 2)
    }
    
    @MainActor
    func testExtractiveSummarization_ShouldHandleEmptyText() {
        // Given
        let emptyText = ""
        
        // When
        let summary = summarizationManager.extractiveSummarize(text: emptyText, maxSentences: 3)
        
        // Then
        XCTAssertNil(summary)
    }
    
    // MARK: - Abstractive Summarization Tests
    
    @MainActor
    func testAbstractiveSummarization_ShouldGenerateNewText() {
        // Given
        let text = """
        The day today is sunny with clear skies. The temperature is 75 degrees Fahrenheit. 
        There is a light breeze from the west. It's a perfect day for outdoor activities.
        """
        
        // When
        let summary = summarizationManager.abstractiveSummarize(text: text, maxWords: 15)
        
        // Then
        XCTAssertNotNil(summary)
        XCTAssertTrue(summary!.count < text.count)
        XCTAssertFalse(text.contains(summary!)) // Should be different text
    }
    
    @MainActor
    func testAbstractiveSummarization_ShouldRespectWordLimit() {
        // Given
        let text = "This is a longer text that should be summarized to a specific word count limit."
        
        // When
        let summary = summarizationManager.abstractiveSummarize(text: text, maxWords: 5)
        
        // Then
        XCTAssertNotNil(summary)
        let wordCount = summary!.components(separatedBy: " ").count
        XCTAssertLessThanOrEqual(wordCount, 5)
    }
    
    // MARK: - Hybrid Summarization Tests
    
    @MainActor
    func testHybridSummarization_ShouldCombineBothApproaches() {
        // Given
        let text = """
        Climate change is a pressing global issue. Rising temperatures are causing polar ice caps to melt. 
        Sea levels are increasing worldwide. Scientists predict severe climate patterns. 
        Renewable energy sources offer sustainable solutions. Solar and wind power are becoming more affordable.
        """
        
        // When
        let summary = summarizationManager.hybridSummarize(text: text, maxLength: 100)
        
        // Then
        XCTAssertNotNil(summary)
        XCTAssertTrue(summary!.count <= 100)
        XCTAssertTrue(summary!.contains("climate change") || summary!.contains("Climate"))
    }
    
    // MARK: - Evaluation Metrics Tests
    
    @MainActor
    func testROUGEScore_ShouldCalculateOverlap() {
        // Given
        let reference = "The cat sat on the mat."
        let candidate = "A cat is sitting on the mat."
        
        // When
        let rougeScore = summarizationManager.calculateROUGEScore(reference: reference, candidate: candidate)
        
        // Then
        XCTAssertGreaterThan(rougeScore, 0.0)
        XCTAssertLessThanOrEqual(rougeScore, 1.0)
    }
    
    @MainActor
    func testBLEUScore_ShouldCalculateTranslationSimilarity() {
        // Given
        let reference = "The day is nice today."
        let candidate = "Today the day is nice."
        
        // When
        let bleuScore = summarizationManager.calculateBLEUScore(reference: reference, candidate: candidate)
        
        // Then
        XCTAssertGreaterThan(bleuScore, 0.0)
        XCTAssertLessThanOrEqual(bleuScore, 1.0)
    }
    
    @MainActor
    func testBERTScore_ShouldCalculateSemanticSimilarity() {
        // Given
        let reference = "The movie was excellent and entertaining."
        let candidate = "The film was great and enjoyable."
        
        // When
        let bertScore = summarizationManager.calculateBERTScore(reference: reference, candidate: candidate)
        
        // Then
        XCTAssertGreaterThan(bertScore, 0.0)
        XCTAssertLessThanOrEqual(bertScore, 1.0)
    }
    
    // MARK: - Practical Implementation Tests
    
    @MainActor
    func testTextPreprocessing_ShouldCleanAndNormalize() {
        // Given
        let dirtyText = "  This   text   has   extra   spaces   and   \n\n\nline breaks.  "
        
        // When
        let cleanedText = summarizationManager.preprocessText(dirtyText)
        
        // Then
        XCTAssertFalse(cleanedText.contains("   "))
        XCTAssertFalse(cleanedText.contains("\n"))
        XCTAssertFalse(cleanedText.hasPrefix(" "))
        XCTAssertFalse(cleanedText.hasSuffix(" "))
    }
    
    @MainActor
    func testFeatureExtraction_ShouldIdentifyKeyElements() {
        // Given
        let text = "Apple Inc. is a technology company based in Cupertino, California. Steve Jobs founded Apple in 1976."
        
        // When
        let features = summarizationManager.extractFeatures(from: text)
        
        // Then
        XCTAssertNotNil(features)
        XCTAssertTrue(features.keywords.contains { $0.lowercased() == "apple" })
        
        // Check for specific entities that should be extracted
        let entityStrings = features.entities.map { $0.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) }
        print("Entities: \(entityStrings)")
        XCTAssertTrue(entityStrings.contains("cupertino"), "Cupertino not found in entities: \(entityStrings)")
        XCTAssertTrue(entityStrings.contains("apple"), "Apple not found in entities: \(entityStrings)")
        XCTAssertTrue(entityStrings.contains("california"), "California not found in entities: \(entityStrings)")
    }
    
    @MainActor
    func testSentenceScoring_ShouldRankByImportance() {
        // Given
        let sentences = [
            "This is an important sentence with key information.",
            "This is a less important sentence.",
            "This sentence contains crucial details about the topic."
        ]
        
        // When
        let scoredSentences = summarizationManager.scoreSentences(sentences)
        
        // Then
        XCTAssertEqual(scoredSentences.count, 3)
        XCTAssertTrue(scoredSentences.allSatisfy { $0.score >= 0.0 })
        XCTAssertTrue(scoredSentences.allSatisfy { $0.score <= 1.0 })
    }
    
    @MainActor
    func testSummaryGeneration_ShouldCreateCoherentText() {
        // Given
        let text = """
        Machine learning is a subset of artificial intelligence. It enables computers to learn from data.
        Deep learning uses neural networks with multiple layers. These technologies are revolutionizing industries.
        """
        
        // When
        let summary = summarizationManager.generateSummary(
            text: text,
            method: .extractive,
            maxLength: 50
        )
        
        // Then
        print("Summary: \(summary ?? "nil")")
        print("Summary length: \(summary?.count ?? 0)")
        XCTAssertNotNil(summary)
        XCTAssertTrue(summary!.count <= 60, "Summary length \(summary!.count) exceeds 60 characters: '\(summary!)'")
        
        // Check that the summary contains key concepts from the original text
        let summaryLower = summary!.lowercased()
        XCTAssertTrue(summaryLower.contains("machine learning") || summaryLower.contains("artificial intelligence"), 
                     "Summary should contain key concepts: \(summary!)")
    }
    
    @MainActor
    func testSummaryComparison_ShouldShowDifferentResults() {
        // Given
        let text = """
        Artificial intelligence is transforming healthcare. AI can analyze medical images faster than humans.
        Machine learning algorithms predict patient outcomes. These technologies improve diagnostic accuracy.
        """
        
        // When
        let extractiveSummary = summarizationManager.generateSummary(
            text: text,
            method: .extractive,
            maxLength: 100
        )
        let abstractiveSummary = summarizationManager.generateSummary(
            text: text,
            method: .abstractive,
            maxLength: 100
        )
        let hybridSummary = summarizationManager.generateSummary(
            text: text,
            method: .hybrid,
            maxLength: 100
        )
        
        // Then
        XCTAssertNotNil(extractiveSummary)
        XCTAssertNotNil(abstractiveSummary)
        XCTAssertNotNil(hybridSummary)
        
        // All summaries should be different
        XCTAssertNotEqual(extractiveSummary, abstractiveSummary)
        XCTAssertNotEqual(abstractiveSummary, hybridSummary)
        XCTAssertNotEqual(extractiveSummary, hybridSummary)
    }
    
    // MARK: - Performance Tests
    
    @MainActor
    func testSummarizationPerformance() {
        // Given
        let longText = String(repeating: "This is a test sentence for performance testing. ", count: 100)
        
        // When & Then
        measure {
            let _ = summarizationManager.generateSummary(
                text: longText,
                method: .extractive,
                maxLength: 200
            )
        }
    }
    
    @MainActor
    func testMultipleSummarizationMethodsPerformance() {
        // Given
        let text = "This is a test text for comparing different summarization methods."
        
        // When & Then
        measure {
            let _ = summarizationManager.compareSummarizationMethods(text: text, maxLength: 50)
        }
    }
} 