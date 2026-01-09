//
//  AIService.swift
//  SlipSplit
//
//  Created by Rayhaan Hanslod on 2025/12/04.
//

import Foundation
import UIKit
import GoogleGenerativeAI

struct ParsedReceiptItem: Codable {
    let name: String
    let price: Double
    let quantity: Int
}

struct ParsedReceiptData: Codable {
    let items: [ParsedReceiptItem]
    let subtotal: Double
    let tax: Double
    let tip: Double
    let total: Double
}

struct TipSuggestion: Codable {
    let suggestedTipPercentage: Int
    let reasoning: String
}

@MainActor
class AIService {
    private let model: GenerativeModel

    init(apiKey: String) {
        print("🔧 Initializing AIService with API key: \(apiKey.prefix(10))...")
        model = GenerativeModel(
            name: "gemini-2.5-flash",
            apiKey: apiKey,
            generationConfig: GenerationConfig(
                temperature: 1,
                topP: 0.95,
                topK: 40,
                maxOutputTokens: 8192,
                responseMIMEType: "application/json"
            )
        )
        print("✅ AIService initialized with model: gemini-2.5-flash")
    }

    func parseReceipt(image: UIImage) async throws -> ParsedReceiptData {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("❌ Failed to convert image to JPEG data")
            throw AIServiceError.imageConversionFailed
        }

        print("✅ Image converted to JPEG (\(imageData.count) bytes)")

        let prompt = """
        You are an expert receipt parser. Extract the items, prices, subtotal, tax, tip, and total from this receipt image.

        Return a JSON object with this exact structure:
        {
            "items": [
                {
                    "name": "Item name",
                    "price": 0.0,
                    "quantity": 1
                }
            ],
            "subtotal": 0.0,
            "tax": 0.0,
            "tip": 0.0,
            "total": 0.0
        }

        Important notes:
        - Price should be the TOTAL price for that item (price * quantity)
        - Quantity defaults to 1 if not specified
        - If tip is not on the receipt, set it to 0
        - All numeric values should be numbers, not strings
        - Extract all line items you can see
        """

        print("📤 Sending request to Gemini API...")

        do {
            let response = try await model.generateContent(
                prompt,
                image
            )

            print("✅ Received response from Gemini")

            guard let text = response.text else {
                print("❌ No text in response")
                throw AIServiceError.noResponse
            }

            print("📝 Response text: \(text.prefix(200))...")

            // Parse the JSON response
            guard let data = text.data(using: .utf8) else {
                print("❌ Failed to convert response to UTF8")
                throw AIServiceError.invalidResponse
            }

            let decoder = JSONDecoder()
            do {
                let parsedData = try decoder.decode(ParsedReceiptData.self, from: data)
                print("✅ Successfully parsed receipt data")
                return parsedData
            } catch {
                print("❌ JSON parsing error: \(error)")
                print("Raw JSON: \(text)")
                throw AIServiceError.invalidResponse
            }
        } catch {
            print("❌ Gemini API error: \(error)")
            print("Error details: \(error.localizedDescription)")
            throw error
        }
    }

    func suggestTip(billTotal: Double, serviceQuality: String) async throws -> TipSuggestion {
        let prompt = """
        You are a helpful assistant that suggests an appropriate tip percentage based on the bill amount and service quality.

        Bill Amount: $\(String(format: "%.2f", billTotal))
        Service Quality: \(serviceQuality.isEmpty ? "Not provided" : serviceQuality)

        Suggest a tip percentage and explain your reasoning.
        For "bad" service, suggest 0-5%. For "average" service, suggest 10-15%. For "good" service, suggest 15-20%. For "excellent" service, suggest 20-25%.

        Return a JSON object with this exact structure:
        {
            "suggestedTipPercentage": 15,
            "reasoning": "Explanation here"
        }

        The suggestedTipPercentage should be an integer between 0 and 100.
        """

        let response = try await model.generateContent(prompt)

        guard let text = response.text else {
            throw AIServiceError.noResponse
        }

        guard let data = text.data(using: .utf8) else {
            throw AIServiceError.invalidResponse
        }

        let decoder = JSONDecoder()
        let suggestion = try decoder.decode(TipSuggestion.self, from: data)

        return suggestion
    }
}

enum AIServiceError: LocalizedError {
    case imageConversionFailed
    case noResponse
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .imageConversionFailed:
            return "Failed to convert image to data"
        case .noResponse:
            return "No response from AI service"
        case .invalidResponse:
            return "Invalid response format from AI service"
        }
    }
}
