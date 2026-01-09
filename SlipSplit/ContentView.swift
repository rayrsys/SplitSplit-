//
//  ContentView.swift
//  SlipSplit
//
//  Created by Rayhaan Hanslod on 2025/12/04.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = BillSplitterViewModel()

    var body: some View {
        ZStack {
            switch viewModel.step {
            case .upload:
                ReceiptUploaderView { image in
                    Task {
                        await viewModel.handleReceiptUpload(image: image)
                    }
                }
            case .parsing:
                ParsingView()
            case .edit:
                BillEditorView(viewModel: viewModel)
            case .summary:
                SummaryView(viewModel: viewModel)
            }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") {
                viewModel.showError = false
            }
        } message: {
            Text(viewModel.errorMessage ?? "An unknown error occurred")
        }
    }
}

#Preview {
    ContentView()
}
