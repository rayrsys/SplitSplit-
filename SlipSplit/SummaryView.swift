//
//  SummaryView.swift
//  SlipSplit
//
//  Created by Rayhaan Hanslod on 2025/12/04.
//

import SwiftUI

struct SummaryView: View {
    @ObservedObject var viewModel: BillSplitterViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Final Bill Summary")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Review the final breakdown for each person.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top)

                // Person shares
                ForEach(Array(viewModel.calculatedShares.enumerated()), id: \.element.id) { index, share in
                    PersonShareCard(
                        share: share,
                        index: index,
                        initials: getPersonInitials(personId: share.personId)
                    )
                }

                // Total summary
                VStack(spacing: 12) {
                    HStack {
                        Text("Total Bill:")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(formatCurrency(totalBill))
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)

                // Start Over Button
                Button(action: viewModel.startOver) {
                    HStack {
                        Image(systemName: "arrow.left")
                        Text("Split Another Bill")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .foregroundColor(.primary)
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

    private func getPersonInitials(personId: String) -> String {
        viewModel.people.first(where: { $0.id == personId })?.initials ?? "?"
    }

    private var totalBill: Double {
        viewModel.calculatedShares.reduce(0) { $0 + $1.totalOwed }
    }

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "ZAR"
        return formatter.string(from: NSNumber(value: amount)) ?? "R\(String(format: "%.2f", amount))"
    }
}

struct PersonShareCard: View {
    let share: CalculatedShare
    let index: Int
    let initials: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)

                    Text(initials)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                }

                Text(share.name.isEmpty ? "Person \(index + 1)" : share.name)
                    .font(.headline)

                Spacer()

                Text(formatCurrency(share.totalOwed))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }

            // Breakdown
            VStack(spacing: 8) {
                HStack {
                    Text("Items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formatCurrency(share.itemsTotal))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Tax")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formatCurrency(share.taxShare))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Tip")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(formatCurrency(share.tipShare))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Divider()

                HStack {
                    Text("Total")
                        .fontWeight(.semibold)
                    Spacer()
                    Text(formatCurrency(share.totalOwed))
                        .fontWeight(.semibold)
                }
            }
            .padding(.horizontal, 8)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "ZAR"
        return formatter.string(from: NSNumber(value: amount)) ?? "R\(String(format: "%.2f", amount))"
    }
}

#Preview {
    SummaryView(viewModel: BillSplitterViewModel())
}
