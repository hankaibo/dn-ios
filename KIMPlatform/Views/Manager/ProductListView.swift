//
//  ProductListView.swift
//  KIMPlatform
//
//  Product list view for Store Manager
//

import SwiftUI
import SwiftData

struct ProductListView: View {
    @StateObject private var viewModel = ProductViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddProduct = false
    @State private var showingFilterSheet = false
    
    // Check if user is manager (has edit permissions)
    private var canEdit: Bool {
        authViewModel.isManager
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading && viewModel.products.isEmpty {
                    ProgressView("Loading products...")
                } else if viewModel.filteredProducts.isEmpty {
                    emptyStateView
                } else {
                    productListContent
                }
            }
            .navigationTitle("Products")
            .searchable(text: $viewModel.searchText, prompt: "Search products")
            .toolbar {
                // Only show add button for managers
                if canEdit {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingAddProduct = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingFilterSheet = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddProduct) {
                ProductFormView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingFilterSheet) {
                filterSheet
            }
            .task {
                viewModel.setModelContext(modelContext)
                await viewModel.fetchProducts()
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
    
    private var productListContent: some View {
        List {
            // Low stock warning section
            if !viewModel.lowStockProducts.isEmpty {
                Section {
                    ForEach(viewModel.lowStockProducts) { product in
                        NavigationLink(destination: ProductDetailView(product: product, viewModel: viewModel)) {
                            ProductRowView(product: product, showLowStockBadge: true)
                        }
                    }
                } header: {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("Low Stock Alert")
                    }
                }
            }
            
            // All products section
            Section {
                ForEach(viewModel.filteredProducts) { product in
                    NavigationLink(destination: ProductDetailView(product: product, viewModel: viewModel)) {
                        ProductRowView(product: product, showLowStockBadge: false)
                    }
                }
            } header: {
                HStack {
                    Text("All Products")
                    Spacer()
                    Text("\(viewModel.filteredProducts.count) items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .refreshable {
            await viewModel.fetchProducts(forceRefresh: true)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "shippingbox")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Products")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(canEdit ? "Add your first product to get started" : "No products available")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            if canEdit {
                Button(action: { showingAddProduct = true }) {
                    Label("Add Product", systemImage: "plus")
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
        }
        .padding()
    }
    
    private var filterSheet: some View {
        NavigationStack {
            List {
                Section("Category") {
                    Button(action: {
                        viewModel.selectedCategory = nil
                        showingFilterSheet = false
                    }) {
                        HStack {
                            Text("All Categories")
                            Spacer()
                            if viewModel.selectedCategory == nil {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    
                    ForEach(viewModel.categories, id: \.self) { category in
                        Button(action: {
                            viewModel.selectedCategory = category
                            showingFilterSheet = false
                        }) {
                            HStack {
                                Text(category)
                                Spacer()
                                if viewModel.selectedCategory == category {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Filter Products")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showingFilterSheet = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Product Row View

struct ProductRowView: View {
    let product: Product
    let showLowStockBadge: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Product image or placeholder
            if let imageUrl = product.imageUrl, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(width: 60, height: 60)
                .cornerRadius(8)
            } else {
                ZStack {
                    Color.gray.opacity(0.2)
                    Image(systemName: "photo")
                        .foregroundColor(.gray)
                }
                .frame(width: 60, height: 60)
                .cornerRadius(8)
            }
            
            // Product info
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                
                Text(product.sku)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text(product.category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                    
                    if showLowStockBadge || product.isLowStock {
                        Text("Low Stock")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.1))
                            .foregroundColor(.orange)
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
            
            // Price and stock
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(product.price as NSDecimalNumber, formatter: currencyFormatter)")
                    .font(.headline)
                
                Text("\(product.stockQuantity) in stock")
                    .font(.caption)
                    .foregroundColor(product.isLowStock ? .orange : .secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }
}

#Preview {
    ProductListView()
        .modelContainer(for: CachedProduct.self, inMemory: true)
}
