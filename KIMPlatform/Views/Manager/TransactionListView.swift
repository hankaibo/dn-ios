//
//  TransactionListView.swift
//  KIMPlatform
//
//  Transaction history view for Store Manager
//

import SwiftUI

struct TransactionListView: View {
    @StateObject private var viewModel = TransactionViewModel()
    @StateObject private var productViewModel = ProductViewModel()
    
    @State private var selectedType: TransactionType?
    @State private var startDate: Date?
    @State private var endDate: Date?
    @State private var selectedProductId: String?
    @State private var showingFilters = false
    @State private var isRefreshing = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter Summary Bar
                if hasActiveFilters {
                    filterSummaryBar
                }
                
                // Transaction List
                if viewModel.isLoading && viewModel.transactions.isEmpty {
                    ProgressView("Loading transactions...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.transactions.isEmpty {
                    emptyStateView
                } else {
                    transactionList
                }
            }
            .navigationTitle("Transaction History")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingFilters = true
                    }) {
                        Image(systemName: hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                TransactionFilterView(
                    selectedType: $selectedType,
                    startDate: $startDate,
                    endDate: $endDate,
                    selectedProductId: $selectedProductId,
                    products: productViewModel.products,
                    onApply: applyFilters,
                    onClear: clearFilters
                )
            }
            .task {
                await loadInitialData()
            }
            .refreshable {
                await refreshData()
            }
        }
    }
    
    // MARK: - Subviews
    
    private var filterSummaryBar: some View {
        HStack {
            Text("Filters Active")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Button("Clear") {
                clearFilters()
            }
            .font(.caption)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.blue.opacity(0.1))
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Transactions Found")
                .font(.headline)
            
            Text("Transactions will appear here once recorded")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var transactionList: some View {
        List {
            ForEach(viewModel.transactions) { transaction in
                NavigationLink(destination: TransactionDetailView(transaction: transaction)) {
                    TransactionRowView(transaction: transaction)
                }
            }
            
            // Load More Button
            if viewModel.hasMorePages {
                HStack {
                    Spacer()
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Button("Load More") {
                            Task {
                                await loadNextPage()
                            }
                        }
                    }
                    Spacer()
                }
                .padding()
            }
        }
        .listStyle(.plain)
    }
    
    // MARK: - Helper Properties
    
    private var hasActiveFilters: Bool {
        selectedType != nil || startDate != nil || endDate != nil || selectedProductId != nil
    }
    
    // MARK: - Data Loading Methods
    
    private func loadInitialData() async {
        await productViewModel.fetchProducts()
        await viewModel.fetchTransactions()
    }
    
    private func refreshData() async {
        await viewModel.refresh(
            startDate: startDate,
            endDate: endDate,
            type: selectedType,
            productId: selectedProductId
        )
    }
    
    private func loadNextPage() async {
        await viewModel.loadNextPage(
            startDate: startDate,
            endDate: endDate,
            type: selectedType,
            productId: selectedProductId
        )
    }
    
    private func applyFilters() {
        Task {
            await viewModel.fetchTransactions(
                page: 1,
                startDate: startDate,
                endDate: endDate,
                type: selectedType,
                productId: selectedProductId
            )
        }
        showingFilters = false
    }
    
    private func clearFilters() {
        selectedType = nil
        startDate = nil
        endDate = nil
        selectedProductId = nil
        
        Task {
            await viewModel.fetchTransactions()
        }
    }
}

// MARK: - Transaction Row View

struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Transaction Type Badge
                Text(transaction.typeDisplayName)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(transaction.type == .sale ? Color.green.opacity(0.2) : Color.blue.opacity(0.2))
                    .foregroundColor(transaction.type == .sale ? .green : .blue)
                    .cornerRadius(4)
                
                Spacer()
                
                // Date
                Text(formatDate(transaction.createdAt))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Quantity and Price
            HStack {
                Text("Qty: \(transaction.quantity)")
                    .font(.subheadline)
                
                Text("×")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(formatCurrency(transaction.unitPrice))
                    .font(.subheadline)
                
                Spacer()
                
                // Total Amount
                Text(formatCurrency(transaction.totalAmount))
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            // Notes (if any)
            if let notes = transaction.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "$0.00"
    }
}

// MARK: - Transaction Detail View

struct TransactionDetailView: View {
    let transaction: Transaction
    
    var body: some View {
        List {
            Section("Transaction Information") {
                DetailRow(label: "Type", value: transaction.typeDisplayName)
                DetailRow(label: "Date", value: formatDate(transaction.createdAt))
                DetailRow(label: "Transaction ID", value: transaction.id)
            }
            
            Section("Product Details") {
                DetailRow(label: "Product ID", value: transaction.productId)
                DetailRow(label: "Quantity", value: "\(transaction.quantity)")
                DetailRow(label: "Unit Price", value: formatCurrency(transaction.unitPrice))
                DetailRow(label: "Total Amount", value: formatCurrency(transaction.totalAmount))
            }
            
            if let notes = transaction.notes, !notes.isEmpty {
                Section("Notes") {
                    Text(notes)
                        .font(.body)
                }
            }
            
            Section("Additional Information") {
                DetailRow(label: "Store ID", value: transaction.storeId)
                DetailRow(label: "User ID", value: transaction.userId)
            }
        }
        .navigationTitle("Transaction Details")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "$0.00"
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

// MARK: - Transaction Filter View

struct TransactionFilterView: View {
    @Binding var selectedType: TransactionType?
    @Binding var startDate: Date?
    @Binding var endDate: Date?
    @Binding var selectedProductId: String?
    
    let products: [Product]
    let onApply: () -> Void
    let onClear: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Transaction Type") {
                    Picker("Type", selection: $selectedType) {
                        Text("All Types").tag(nil as TransactionType?)
                        Text("Sale").tag(TransactionType.sale as TransactionType?)
                        Text("Incoming").tag(TransactionType.incoming as TransactionType?)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Date Range") {
                    Toggle("Filter by Start Date", isOn: Binding(
                        get: { startDate != nil },
                        set: { if !$0 { startDate = nil } else { startDate = Date() } }
                    ))
                    
                    if startDate != nil {
                        DatePicker(
                            "Start Date",
                            selection: Binding(
                                get: { startDate ?? Date() },
                                set: { startDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                    
                    Toggle("Filter by End Date", isOn: Binding(
                        get: { endDate != nil },
                        set: { if !$0 { endDate = nil } else { endDate = Date() } }
                    ))
                    
                    if endDate != nil {
                        DatePicker(
                            "End Date",
                            selection: Binding(
                                get: { endDate ?? Date() },
                                set: { endDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                }
                
                Section("Product") {
                    Picker("Product", selection: $selectedProductId) {
                        Text("All Products").tag(nil as String?)
                        ForEach(products) { product in
                            Text(product.name).tag(product.id as String?)
                        }
                    }
                }
                
                Section {
                    Button("Apply Filters") {
                        onApply()
                    }
                    .frame(maxWidth: .infinity)
                    
                    Button("Clear All Filters") {
                        onClear()
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Filter Transactions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TransactionListView()
}
