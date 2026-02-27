//
//  ProductViewModel.swift
//  KIMPlatform
//
//  ViewModel for product management
//

import Foundation
import SwiftUI
import SwiftData

@MainActor
class ProductViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var filteredProducts: [Product] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = "" {
        didSet {
            filterProducts()
        }
    }
    @Published var selectedCategory: String? {
        didSet {
            filterProducts()
        }
    }
    
    private let apiService = APIService.shared
    private var modelContext: ModelContext?
    
    var categories: [String] {
        Array(Set(products.map { $0.category })).sorted()
    }
    
    var lowStockProducts: [Product] {
        products.filter { $0.isLowStock }
    }
    
    // MARK: - Initialization
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - CRUD Operations
    
    func fetchProducts(forceRefresh: Bool = false) async {
        isLoading = true
        errorMessage = nil
        
        // Try to load from cache first if not forcing refresh
        if !forceRefresh, let cachedProducts = loadFromCache() {
            products = cachedProducts
            filteredProducts = cachedProducts
            isLoading = false
            
            // Fetch in background to update cache
            Task {
                await fetchFromAPI()
            }
            return
        }
        
        await fetchFromAPI()
        isLoading = false
    }
    
    func createProduct(request: CreateProductRequest) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let product: Product = try await apiService.request(
                endpoint: "/products",
                method: "POST",
                body: request
            )
            
            // Add to local list
            products.append(product)
            filterProducts()
            
            // Save to cache
            saveToCache(product)
            
            isLoading = false
            return true
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        } catch {
            errorMessage = "Failed to create product"
            isLoading = false
            return false
        }
    }
    
    func updateProduct(id: String, request: UpdateProductRequest) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let product: Product = try await apiService.request(
                endpoint: "/products/\(id)",
                method: "PATCH",
                body: request
            )
            
            // Update in local list
            if let index = products.firstIndex(where: { $0.id == id }) {
                products[index] = product
                filterProducts()
            }
            
            // Update cache
            updateCache(product)
            
            isLoading = false
            return true
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        } catch {
            errorMessage = "Failed to update product"
            isLoading = false
            return false
        }
    }
    
    func deleteProduct(id: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            try await apiService.requestWithoutResponse(
                endpoint: "/products/\(id)",
                method: "DELETE"
            )
            
            // Remove from local list
            products.removeAll { $0.id == id }
            filterProducts()
            
            // Remove from cache
            deleteFromCache(id: id)
            
            isLoading = false
            return true
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        } catch {
            errorMessage = "Failed to delete product"
            isLoading = false
            return false
        }
    }
    
    func getProduct(id: String) async -> Product? {
        do {
            let product: Product = try await apiService.request(
                endpoint: "/products/\(id)",
                method: "GET"
            )
            return product
        } catch {
            errorMessage = "Failed to fetch product details"
            return nil
        }
    }
    
    func fetchLowStockProducts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let products: [Product] = try await apiService.request(
                endpoint: "/products/low-stock",
                method: "GET"
            )
            
            self.products = products
            filterProducts()
            
            isLoading = false
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isLoading = false
        } catch {
            errorMessage = "Failed to fetch low stock products"
            isLoading = false
        }
    }
    
    // MARK: - Filtering
    
    private func filterProducts() {
        var filtered = products
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { product in
                product.name.localizedCaseInsensitiveContains(searchText) ||
                product.sku.localizedCaseInsensitiveContains(searchText) ||
                product.category.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        filteredProducts = filtered
    }
    
    // MARK: - Private API Methods
    
    private func fetchFromAPI() async {
        do {
            let products: [Product] = try await apiService.request(
                endpoint: "/products",
                method: "GET"
            )
            
            self.products = products
            filterProducts()
            
            // Update cache
            clearCache()
            products.forEach { saveToCache($0) }
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "Failed to fetch products"
        }
    }
    
    // MARK: - Cache Management
    
    private func loadFromCache() -> [Product]? {
        guard let context = modelContext else { return nil }
        
        let descriptor = FetchDescriptor<CachedProduct>(
            sortBy: [SortDescriptor(\.name)]
        )
        
        do {
            let cachedProducts = try context.fetch(descriptor)
            return cachedProducts.map { $0.toProduct() }
        } catch {
            print("Failed to load from cache: \(error)")
            return nil
        }
    }
    
    private func saveToCache(_ product: Product) {
        guard let context = modelContext else { return }
        
        let cachedProduct = CachedProduct(from: product)
        context.insert(cachedProduct)
        
        do {
            try context.save()
        } catch {
            print("Failed to save to cache: \(error)")
        }
    }
    
    private func updateCache(_ product: Product) {
        guard let context = modelContext else { return }
        
        let predicate = #Predicate<CachedProduct> { $0.id == product.id }
        let descriptor = FetchDescriptor<CachedProduct>(predicate: predicate)
        
        do {
            if let existing = try context.fetch(descriptor).first {
                // Update existing cached product
                existing.name = product.name
                existing.category = product.category
                existing.price = NSDecimalNumber(decimal: product.price).doubleValue
                existing.stockQuantity = product.stockQuantity
                existing.lowStockThreshold = product.lowStockThreshold
                existing.imageUrl = product.imageUrl
                existing.updatedAt = product.updatedAt
                existing.lastSyncedAt = Date()
                
                try context.save()
            }
        } catch {
            print("Failed to update cache: \(error)")
        }
    }
    
    private func deleteFromCache(id: String) {
        guard let context = modelContext else { return }
        
        let predicate = #Predicate<CachedProduct> { $0.id == id }
        let descriptor = FetchDescriptor<CachedProduct>(predicate: predicate)
        
        do {
            if let existing = try context.fetch(descriptor).first {
                context.delete(existing)
                try context.save()
            }
        } catch {
            print("Failed to delete from cache: \(error)")
        }
    }
    
    private func clearCache() {
        guard let context = modelContext else { return }
        
        do {
            try context.delete(model: CachedProduct.self)
            try context.save()
        } catch {
            print("Failed to clear cache: \(error)")
        }
    }
}
