//
//  BillSplitterViewModel.swift
//  SlipSplit
//
//  Created by Rayhaan Hanslod on 2025/12/04.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class BillSplitterViewModel: ObservableObject {
    @Published var step: AppStep = .upload
    @Published var receipt: ReceiptData?
    @Published var people: [Person] = []
    @Published var tipPercent: Int = 15
    @Published var calculatedShares: [CalculatedShare] = []
    @Published var splitMethod: SplitMethod = .itemByItem
    @Published var tipSplitMethod: TipSplitMethod = .equal

    @Published var errorMessage: String?
    @Published var showError: Bool = false

    private var aiService: AIService?

    init() {
        // Initialize AI service with API key from Config
        let apiKey = Config.googleAIAPIKey
        if !apiKey.isEmpty && apiKey != "YOUR_GOOGLE_AI_API_KEY_HERE" {
            aiService = AIService(apiKey: apiKey)
        }
    }

    // MARK: - Receipt Upload & Parsing

    func handleReceiptUpload(image: UIImage) async {
        guard let aiService = aiService else {
            errorMessage = "AI service not configured. Please set GOOGLE_AI_API_KEY."
            showError = true
            return
        }

        step = .parsing

        do {
            let parsedData = try await aiService.parseReceipt(image: image)

            // Convert parsed data to receipt data with IDs
            var items: [Item] = []
            for parsedItem in parsedData.items {
                let quantity = parsedItem.quantity
                let pricePerUnit = parsedItem.price / Double(quantity)

                // Create separate items for each quantity
                for _ in 0..<quantity {
                    items.append(Item(
                        name: parsedItem.name,
                        price: pricePerUnit,
                        quantity: nil,
                        assignedTo: [],
                        splitPercentages: nil
                    ))
                }
            }

            receipt = ReceiptData(
                items: items,
                subtotal: parsedData.subtotal,
                tax: parsedData.tax,
                tip: parsedData.tip,
                total: parsedData.total
            )

            // Initialize with one person
            people = [Person(name: "", initials: "P1")]

            step = .edit
        } catch {
            errorMessage = "Failed to parse receipt: \(error.localizedDescription)"
            showError = true
            step = .upload
        }
    }

    // MARK: - Person Management

    func addPerson() {
        let personNumber = people.count + 1
        people.append(Person(
            name: "",
            initials: "P\(personNumber)"
        ))
    }

    func updatePersonName(id: String, newName: String) {
        if let index = people.firstIndex(where: { $0.id == id }) {
            let personNumber = index + 1
            let newInitials = getInitials(from: newName).isEmpty ? "P\(personNumber)" : getInitials(from: newName)
            people[index] = Person(id: id, name: newName, initials: newInitials)
        }
    }

    func removePerson(id: String) {
        people.removeAll(where: { $0.id == id })

        // Remove person from item assignments
        if var updatedReceipt = receipt {
            updatedReceipt.items = updatedReceipt.items.map { item in
                var updatedItem = item
                updatedItem.assignedTo = item.assignedTo.filter { $0 != id }

                // Remove from split percentages and redistribute
                if var splitPercentages = item.splitPercentages, splitPercentages[id] != nil {
                    let removedPercent = splitPercentages[id] ?? 0
                    splitPercentages.removeValue(forKey: id)

                    let remainingPeople = Array(splitPercentages.keys)
                    if !remainingPeople.isEmpty {
                        let addPerPerson = removedPercent / Double(remainingPeople.count)
                        for personId in remainingPeople {
                            splitPercentages[personId]? += addPerPerson
                        }
                        updatedItem.splitPercentages = splitPercentages
                    } else {
                        updatedItem.splitPercentages = nil
                    }
                }

                return updatedItem
            }
            receipt = updatedReceipt
        }
    }

    // MARK: - Item Assignment

    func toggleItemAssignment(itemId: String, personId: String) {
        guard var updatedReceipt = receipt else { return }

        if let itemIndex = updatedReceipt.items.firstIndex(where: { $0.id == itemId }) {
            var item = updatedReceipt.items[itemIndex]

            let isCurrentlyAssigned = item.assignedTo.contains(personId)

            if isCurrentlyAssigned {
                // Remove assignment
                item.assignedTo.removeAll(where: { $0 == personId })

                // Remove from split percentages and redistribute
                if var splitPercentages = item.splitPercentages, splitPercentages[personId] != nil {
                    let removedPercent = splitPercentages[personId] ?? 0
                    splitPercentages.removeValue(forKey: personId)

                    let remainingPeople = item.assignedTo
                    if !remainingPeople.isEmpty {
                        let addPerPerson = removedPercent / Double(remainingPeople.count)
                        for id in remainingPeople {
                            splitPercentages[id]? += addPerPerson
                        }
                        item.splitPercentages = splitPercentages
                    } else {
                        item.splitPercentages = nil
                    }
                }
            } else {
                // Add assignment
                item.assignedTo.append(personId)

                // Redistribute split percentages to equal split
                if item.assignedTo.count > 1 {
                    let equalPercent = 100.0 / Double(item.assignedTo.count)
                    var newSplitPercentages: [String: Double] = [:]
                    for id in item.assignedTo {
                        newSplitPercentages[id] = equalPercent
                    }
                    item.splitPercentages = newSplitPercentages
                }
            }

            updatedReceipt.items[itemIndex] = item
            receipt = updatedReceipt
        }
    }

    // MARK: - Calculate Shares

    func calculateShares() {
        guard let receipt = receipt, !people.isEmpty else { return }

        let tipAmount = receipt.subtotal * (Double(tipPercent) / 100.0)
        let totalBill = receipt.subtotal + receipt.tax + tipAmount

        var shares: [CalculatedShare]

        if splitMethod == .equally {
            // Equal split
            let sharePerPerson = totalBill / Double(people.count)
            let itemsShare = receipt.subtotal / Double(people.count)
            let taxShare = receipt.tax / Double(people.count)
            let tipShare = tipAmount / Double(people.count)

            shares = people.map { person in
                CalculatedShare(
                    personId: person.id,
                    name: person.name,
                    itemsTotal: itemsShare,
                    taxShare: taxShare,
                    tipShare: tipShare,
                    totalOwed: sharePerPerson
                )
            }
        } else {
            // Item by item splitting
            var tempShares: [[String: Any]] = people.map { person in
                [
                    "personId": person.id,
                    "name": person.name,
                    "itemsTotal": 0.0,
                    "taxShare": 0.0,
                    "tipShare": 0.0
                ]
            }

            var totalAssignedValue = 0.0

            for item in receipt.items {
                if !item.assignedTo.isEmpty {
                    // Use custom percentages if available, otherwise equal split
                    if let splitPercentages = item.splitPercentages, !splitPercentages.isEmpty {
                        // Custom percentage split
                        for personId in item.assignedTo {
                            let percentage = splitPercentages[personId] ?? 0
                            let personShare = (item.price * percentage) / 100.0

                            if let index = tempShares.firstIndex(where: { $0["personId"] as? String == personId }) {
                                if let currentTotal = tempShares[index]["itemsTotal"] as? Double {
                                    tempShares[index]["itemsTotal"] = currentTotal + personShare
                                }
                                totalAssignedValue += personShare
                            }
                        }
                    } else {
                        // Equal split
                        let sharePerPerson = item.price / Double(item.assignedTo.count)
                        for personId in item.assignedTo {
                            if let index = tempShares.firstIndex(where: { $0["personId"] as? String == personId }) {
                                if let currentTotal = tempShares[index]["itemsTotal"] as? Double {
                                    tempShares[index]["itemsTotal"] = currentTotal + sharePerPerson
                                }
                                totalAssignedValue += sharePerPerson
                            }
                        }
                    }
                }
            }

            let distributableSubtotal = totalAssignedValue > 0 ? totalAssignedValue : receipt.subtotal

            shares = tempShares.map { shareDict in
                let personId = shareDict["personId"] as! String
                let name = shareDict["name"] as! String
                let itemsTotal = shareDict["itemsTotal"] as! Double

                let proportion = distributableSubtotal > 0 ? itemsTotal / distributableSubtotal : 1.0 / Double(people.count)
                let taxShare = receipt.tax * proportion

                // Calculate tip based on selected method
                let tipShare: Double
                if tipSplitMethod == .equal {
                    tipShare = tipAmount / Double(people.count)
                } else {
                    // Proportional to items ordered
                    tipShare = tipAmount * proportion
                }

                let totalOwed = itemsTotal + taxShare + tipShare

                return CalculatedShare(
                    personId: personId,
                    name: name,
                    itemsTotal: itemsTotal,
                    taxShare: taxShare,
                    tipShare: tipShare,
                    totalOwed: totalOwed
                )
            }
        }

        calculatedShares = shares
        step = .summary
    }

    // MARK: - Utilities

    func startOver() {
        step = .upload
        receipt = nil
        people = []
        tipPercent = 15
        calculatedShares = []
        splitMethod = .itemByItem
        tipSplitMethod = .equal
    }

    private func getInitials(from name: String) -> String {
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            return ""
        }

        let names = name.trimmingCharacters(in: .whitespaces).split(separator: " ")
        if names.count > 1 {
            let firstInitial = names.first?.first.map(String.init) ?? ""
            let lastInitial = names.last?.first.map(String.init) ?? ""
            return "\(firstInitial)\(lastInitial)".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
}
