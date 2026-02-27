//
//  StaffTransactionListView.swift
//  KIMPlatform
//
//  Basic transaction history view for Store Staff (read-only)
//

import SwiftUI

struct StaffTransactionListView: View {
    @StateObject private var viewModel = TransactionViewModel()
    @State private var selectedType: TransactionType?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Simple filter by type
                Picker("Transaction Type", selection: $selectedType) {
                    Text("All").tag(nil as TransactionType?)
                    Text("Incoming").tag(TransactionType.incoming as TransactionType?)
                    Text("Sale").tag(TransactionType.sale as TransactionType?)
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Transaction list
                if viewModel.isLoading && viewModel.transactions.isEmpty {
                    ProgressView("Loading transactions...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.transactions.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No transactions yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredTransactions) { transaction in
                            StaffTransactionRow(transaction: transaction)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.fetchTransactions()
                    }
                }
            }
            .navigationTitle("Transaction History")
            .task {
                await viewModel.fetchTransactions()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    private var filteredTransactions: [Transaction] {
        guard let type = selectedType else {
            return viewModel.transactions
        }
        return viewModel.transactions.filter { $0.type == type }
    }
}

// Simplified transaction row for staff
struct StaffTransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Transaction type badge
                Text(transaction.type == .incoming ? "IN" : "SALE")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(transaction.type == .incoming ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                    .foregroundColor(transaction.type == .incoming ? .blue : .green)
                    .cornerRadius(6)
                
                Spacer()
                
                // Amount
                Text(String(format: "¥%.2f", transaction.totalAmount))
                    .font(.headline)
                    .foregroundColor(transaction.type == .incoming ? .blue : .green)
            }
            
            // Product info
            Text("Product ID: \(transaction.productId)")
                .font(.subheadline)
            
            // Quantity
            Text("Quantity: \(transaction.quantity)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Date
            Text(transaction.createdAt, style: .date)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    StaffTransactionListView()
        .environmentObject(AuthViewModel())
}
