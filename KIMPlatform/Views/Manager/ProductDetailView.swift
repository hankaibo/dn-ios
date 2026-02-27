//
//  ProductDetailView.swift
//  KIMPlatform
//
//  Detailed view for a single product
//

import SwiftUI

struct ProductDetailView: View {
    let product: Product
    @ObservedObject var viewModel: ProductViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    @State private var isDeleting = false
    
    // Check if user is manager (has edit permissions)
    private var canEdit: Bool {
        authViewModel.isManager
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Product image
                productImageSection
                
                // Basic info
                VStack(alignment: .leading, spacing: 16) {
                    // Name and SKU
                    VStack(alignment: .leading, spacing: 8) {
                        Text(product.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        HStack {
                            Text("SKU: \(product.sku)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text(product.category)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                    
                    Divider()
                    
                    // Price
                    HStack {
                        Text("Price")
                            .font(.headline)
                        Spacer()
                        Text("$\(product.price as NSDecimalNumber, formatter: currencyFormatter)")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                    
                    Divider()
                    
                    // Stock information
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Inventory")
                            .font(.headline)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Current Stock")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("\(product.stockQuantity)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(product.isLowStock ? .orange : .primary)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Low Stock Threshold")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("\(product.lowStockThreshold)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                            }
                        }
                        
                        if product.isLowStock {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)
                                Text("Stock level is below threshold")
                                    .font(.subheadline)
                                    .foregroundColor(.orange)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    
                    Divider()
                    
                    // Timestamps
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Created")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(product.createdAt, style: .date)
                                .font(.subheadline)
                        }
                        
                        HStack {
                            Text("Last Updated")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(product.updatedAt, style: .date)
                                .font(.subheadline)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(radius: 2)
            }
            .padding()
        }
        .navigationTitle("Product Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Only show edit/delete menu for managers
            if canEdit {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingEditSheet = true }) {
                            Label("Edit", systemImage: "pencil")
                        }
                        
                        Button(role: .destructive, action: { showingDeleteAlert = true }) {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            ProductFormView(viewModel: viewModel, productToEdit: product)
        }
        .alert("Delete Product", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                Task {
                    await deleteProduct()
                }
            }
        } message: {
            Text("Are you sure you want to delete \(product.name)? This action cannot be undone.")
        }
        .overlay {
            if isDeleting {
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    ProgressView("Deleting...")
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(10)
                }
            }
        }
    }
    
    private var productImageSection: some View {
        Group {
            if let imageUrl = product.imageUrl, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Color.gray.opacity(0.2)
                            ProgressView()
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        ZStack {
                            Color.gray.opacity(0.2)
                            VStack {
                                Image(systemName: "photo")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                                Text("Failed to load image")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 300)
                .frame(maxWidth: .infinity)
                .cornerRadius(12)
            } else {
                ZStack {
                    Color.gray.opacity(0.2)
                    VStack {
                        Image(systemName: "photo")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No image")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(height: 300)
                .frame(maxWidth: .infinity)
                .cornerRadius(12)
            }
        }
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }
    
    private func deleteProduct() async {
        isDeleting = true
        let success = await viewModel.deleteProduct(id: product.id)
        isDeleting = false
        
        if success {
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        ProductDetailView(
            product: Product(
                id: "1",
                storeId: "store1",
                name: "Sample T-Shirt",
                sku: "TSH-001",
                category: "Shirts",
                price: 29.99,
                stockQuantity: 5,
                lowStockThreshold: 10,
                imageUrl: nil,
                createdAt: Date(),
                updatedAt: Date()
            ),
            viewModel: ProductViewModel()
        )
    }
}
