//
//  Models.swift
//  SlipSplit
//
//  Created by Rayhaan Hanslod on 2025/12/04.
//

import Foundation

struct Person: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var initials: String

    init(id: String = UUID().uuidString, name: String = "", initials: String = "") {
        self.id = id
        self.name = name
        self.initials = initials
    }
}

struct Item: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var price: Double
    var quantity: Int?
    var assignedTo: [String] // array of person ids
    var splitPercentages: [String: Double]? // custom split percentages (optional)

    init(id: String = UUID().uuidString, name: String, price: Double, quantity: Int? = nil, assignedTo: [String] = [], splitPercentages: [String: Double]? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.quantity = quantity
        self.assignedTo = assignedTo
        self.splitPercentages = splitPercentages
    }
}

struct ReceiptData: Codable, Equatable {
    var items: [Item]
    var subtotal: Double
    var tax: Double
    var tip: Double
    var total: Double
}

struct CalculatedShare: Identifiable, Equatable {
    let personId: String
    let name: String
    let itemsTotal: Double
    let taxShare: Double
    let tipShare: Double
    let totalOwed: Double

    var id: String { personId }
}

enum AppStep {
    case upload
    case parsing
    case edit
    case summary
}

enum SplitMethod {
    case itemByItem
    case equally
}

enum TipSplitMethod {
    case equal
    case proportional
}
