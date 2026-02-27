//
//  QuickEntryView.swift
//  KIMPlatform
//
//  Quick entry view for Store Staff
//

import SwiftUI

struct QuickEntryView: View {
    @StateObject private var transactionViewModel = TransactionViewModel()
    @StateObject private var productViewModel = ProductViewModel()
    
    @State private var selectedProduct: Product?
    @State private var transactionType: TransactionType = .sale
    @State private var quantity: String = ""
    @State private var unitPrice: String = ""
    @State private var notes: String = ""
    @State private var showingProductPicker = false
    @State private var searchText = ""
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    
    var totalAmount: Decimal {
        guard let qty = Int(quantity),
              let price = Decimal(string: unitPrice) else {
            return 0
        }
        return Decimal(qty) * price
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Transaction Type Section
                Section("Transaction Type") {
                    Picker("Type", selection: $transactionType) {
                        Text("Sale").tag(TransactionType.sale)
                        Text("Incoming").tag(TransactionType.incoming)
                    }
                    .pickerStyle(.segmented)
                }
                
                // Product Selection Section
                Section("Product") {
                    if let product = selectedProduct {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.name)
                                    .font(.headline)
                                Text("SKU: \(product.sku)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Stock: \(product.stockQuantity)")
                                    .font(.caption)
                                    .foregroundColor(product.isLowStock ? .red : .secondary)
                            }
                            
                            Spacer()
                            
                            Button("Change") {
                                showingProductPicker = true
                            }
                            .buttonStyle(.bordered)
                        }
                    } else {
                        Button(action: {
                            showingProductPicker = true
                        }) {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                Text("Select Product")
                            }
                        }
                    }
                }
                
                // Quantity and Price Section
                Section("Details") {
                    HStack {
                        Text("Quantity")
                        Spacer()
                        TextField("0", text: $quantity)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    HStack {
                        Text("Unit Price")
                        Spacer()
                        TextField("0.00", text: $unitPrice)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    HStack {
                        Text("Total Amount")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(formatCurrency(totalAmount))
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                }
                
                // Notes Section
                Section("Notes (Optional)") {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
                
                // Submit Button
                Section {
                    Button(action: submitTransaction) {
                        HStack {
                            Spacer()
                            if transactionViewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(.circular)
                            } else {
                                Text("Submit Transaction")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(!isFormValid || transactionViewModel.isLoading)
                }
            }
            .navigationTitle("Quick Entry")
            .sheet(isPresented: $showingProductPicker) {
                ProductPickerView(
                    productViewModel: productViewModel,
                    selectedProduct: $selectedProduct,
                    searchText: $searchText
                )
            }
            .alert("Success", isPresented: $showingSuccessAlert) {
                Button("OK") {
                    resetForm()
                }
            } message: {
                Text("Transaction recorded successfully")
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(transactionViewModel.errorMessage ?? "An error occurred")
            }
            .task {
                await productViewModel.fetchProducts()
            }
            .onAppear {
                // Pre-fill unit price when product is selected
                if let product = selectedProduct, unitPrice.isEmpty {
                    unitPrice = "\(product.price)"
                }
            }
            .onChange(of: selectedProduct) { oldValue, newValue in
                if let product = newValue {
                    unitPrice = "\(product.price)"
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private var isFormValid: Bool {
        guard selectedProduct != nil,
              let qty = Int(quantity), qty > 0,
              let price = Decimal(string: unitPrice), price > 0 else {
            return false
        }
        return true
    }
    
    private func submitTransaction() {
        guard let product = selectedProduct,
              let qty = Int(quantity),
              let price = Decimal(string: unitPrice) else {
            return
        }
        
        Task {
            let success = await transactionViewModel.createTransaction(
                productId: product.id,
                type: transactionType,
                quantity: qty,
                unitPrice: price,
                notes: notes.isEmpty ? nil : notes
            )
            
            if success {
                showingSuccessAlert = true
                // Refresh product list to update stock quantities
                await productViewModel.fetchProducts(forceRefresh: true)
            } else {
                showingErrorAlert = true
            }
        }
    }
    
    private func resetForm() {
        selectedProduct = nil
        quantity = ""
        unitPrice = ""
        notes = ""
        transactionType = .sale
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "$0.00"
    }
}

// MARK: - Product Picker View

struct ProductPickerView: View {
    @ObservedObject var productViewModel: ProductViewModel
    @Binding var selectedProduct: Product?
    @Binding var searchText: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                if productViewModel.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                } else if productViewModel.filteredProducts.isEmpty {
                    Text("No products found")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(productViewModel.filteredProducts) { product in
                        Button(action: {
                            selectedProduct = product
                            dismiss()
                        }) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(product.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    HStack {
                                        Text("SKU: \(product.sku)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        
                                        Spacer()
                                        
                                        Text("Stock: \(product.stockQuantity)")
                                            .font(.caption)
                                            .foregroundColor(product.isLowStock ? .red : .secondary)
                                    }
                                    
                                    Text(formatCurrency(product.price))
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                                
                                Spacer()
                                
                                if selectedProduct?.id == product.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Product")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search products")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onChange(of: searchText) { oldValue, newValue in
                productViewModel.searchText = newValue
            }
        }
    }
    
    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "$0.00"
    }
}

#Preview {
    QuickEntryView()
}
