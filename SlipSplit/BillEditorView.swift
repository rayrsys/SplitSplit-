//
//  BillEditorView.swift
//  SlipSplit
//
//  Created by Rayhaan Hanslod on 2025/12/04.
//

import SwiftUI

struct BillEditorView: View {
    @ObservedObject var viewModel: BillSplitterViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Split Method Selection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Splitting Method")
                        .font(.title3)
                        .fontWeight(.bold)

                    Text("Choose how you want to split the bill.")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    HStack(spacing: 12) {
                        SplitMethodButton(
                            title: "Split by Item",
                            icon: "list.bullet.rectangle",
                            isSelected: viewModel.splitMethod == .itemByItem
                        ) {
                            viewModel.splitMethod = .itemByItem
                        }

                        SplitMethodButton(
                            title: "Split Equally",
                            icon: "person.3",
                            isSelected: viewModel.splitMethod == .equally
                        ) {
                            viewModel.splitMethod = .equally
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)

                // Manage Group
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "person.3")
                            .foregroundColor(.blue)
                        Text("Manage Group")
                            .font(.title3)
                            .fontWeight(.bold)
                    }

                    Text("Add people to split the bill with.")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.people.enumerated()), id: \.element.id) { index, person in
                            PersonRow(
                                person: person,
                                index: index,
                                canRemove: viewModel.people.count > 1,
                                onUpdate: { newName in
                                    viewModel.updatePersonName(id: person.id, newName: newName)
                                },
                                onRemove: {
                                    viewModel.removePerson(id: person.id)
                                }
                            )
                        }
                    }

                    Button(action: viewModel.addPerson) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Person")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)

                // Assign Items (only for item-by-item)
                if viewModel.splitMethod == .itemByItem {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "list.bullet.rectangle")
                                .foregroundColor(.blue)
                            Text("Assign Items")
                                .font(.title3)
                                .fontWeight(.bold)
                        }

                        Text("Assign each item to one or more people.")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if let receipt = viewModel.receipt {
                            VStack(spacing: 12) {
                                ForEach(receipt.items) { item in
                                    ItemRow(
                                        item: item,
                                        people: viewModel.people,
                                        onToggleAssignment: { personId in
                                            viewModel.toggleItemAssignment(itemId: item.id, personId: personId)
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                }

                // Tax & Tip
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "percent")
                            .foregroundColor(.blue)
                        Text("Tax & Tip")
                            .font(.title3)
                            .fontWeight(.bold)
                    }

                    Text("Adjust the tip percentage.")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let receipt = viewModel.receipt {
                        HStack {
                            Text("Tax")
                                .fontWeight(.medium)
                            Spacer()
                            Text(formatCurrency(receipt.tax))
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)

                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Tip (\(viewModel.tipPercent)%)")
                                    .fontWeight(.medium)
                                Spacer()
                                Text(formatCurrency(receipt.subtotal * Double(viewModel.tipPercent) / 100.0))
                                    .foregroundColor(.secondary)
                            }

                            Slider(value: Binding(
                                get: { Double(viewModel.tipPercent) },
                                set: { viewModel.tipPercent = Int($0) }
                            ), in: 0...50, step: 1)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)

                // Calculate Button
                Button(action: viewModel.calculateShares) {
                    HStack {
                        Text("Calculate Shares")
                            .fontWeight(.semibold)
                        Image(systemName: "arrow.right")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
                }
                .padding(.vertical)
            }
            .padding()
        }
        .background(
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.05),
                    Color.purple.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "ZAR"
        return formatter.string(from: NSNumber(value: amount)) ?? "R\(String(format: "%.2f", amount))"
    }
}

struct SplitMethodButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .foregroundColor(isSelected ? .blue : .primary)
    }
}

struct PersonRow: View {
    let person: Person
    let index: Int
    let canRemove: Bool
    let onUpdate: (String) -> Void
    let onRemove: () -> Void

    @State private var name: String

    init(person: Person, index: Int, canRemove: Bool, onUpdate: @escaping (String) -> Void, onRemove: @escaping () -> Void) {
        self.person = person
        self.index = index
        self.canRemove = canRemove
        self.onUpdate = onUpdate
        self.onRemove = onRemove
        _name = State(initialValue: person.name)
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 40, height: 40)

                Text(person.initials)
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
                    .font(.caption)
            }

            TextField("Person \(index + 1)", text: $name)
                .onChange(of: name) { newValue in
                    onUpdate(newValue)
                }
                .padding(8)
                .background(Color(.systemGray5))
                .cornerRadius(8)

            if canRemove {
                Button(action: onRemove) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .padding(8)
            }
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ItemRow: View {
    let item: Item
    let people: [Person]
    let onToggleAssignment: (String) -> Void

    @State private var showAssignmentSheet = false

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .fontWeight(.medium)
                Text(formatCurrency(item.price))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button(action: { showAssignmentSheet = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "person.2")
                        .font(.caption)
                    Text(getAssignmentDisplay())
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .sheet(isPresented: $showAssignmentSheet) {
            AssignmentSheet(
                item: item,
                people: people,
                onToggle: onToggleAssignment
            )
        }
    }

    private func getAssignmentDisplay() -> String {
        if item.assignedTo.isEmpty {
            return "Assign (0)"
        }

        let assignedInitials = item.assignedTo.compactMap { personId in
            people.first(where: { $0.id == personId })?.initials
        }

        if assignedInitials.count <= 3 {
            return "(\(assignedInitials.joined(separator: ", ")))"
        } else {
            return "(\(assignedInitials.count))"
        }
    }

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "ZAR"
        return formatter.string(from: NSNumber(value: amount)) ?? "R\(String(format: "%.2f", amount))"
    }
}

struct AssignmentSheet: View {
    let item: Item
    let people: [Person]
    let onToggle: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                ForEach(people) { person in
                    Button(action: {
                        onToggle(person.id)
                    }) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(Color.blue)
                                    .frame(width: 32, height: 32)

                                Text(person.initials)
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                    .font(.caption2)
                            }

                            Text(person.name.isEmpty ? "Person" : person.name)
                                .foregroundColor(.primary)

                            Spacer()

                            if item.assignedTo.contains(person.id) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Assign: \(item.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    BillEditorView(viewModel: BillSplitterViewModel())
}
