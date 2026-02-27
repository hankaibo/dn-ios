//
//  Product.swift
//  KIMPlatform
//
//  Model representing a product in the inventory
//

import Foundation
import SwiftData

struct Product: Codable, Identifiable {
    let id: String
    let storeId: String
    let name: String
    let sku: String
    let category: String
    let price: Decimal
    let stockQuantity: Int
    let lowStockThreshold: Int
    let imageUrl: String?
    let createdAt: Date
    let updatedAt: Date
    
    var isLowStock: Bool {
        stockQuantity <= lowStockThreshold
    }
}

// MARK: - DTOs

struct CreateProductRequest: Codable {
    let name: String
    let sku: String
    let category: String
    let price: Decimal
    let stockQuantity: Int
    let lowStockThreshold: Int
    let imageUrl: String?
}

struct UpdateProductRequest: Codable {
    let name: String?
    let category: String?
    let price: Decimal?
    let stockQuantity: Int?
    let lowStockThreshold: Int?
    let imageUrl: String?
}

struct ProductListResponse: Codable {
    let products: [Product]
    let total: Int
    let page: Int
    let limit: Int
}

// MARK: - SwiftData Model for Local Caching

@Model
final class CachedProduct {
    @Attribute(.unique) var id: String
    var storeId: String
    var name: String
    var sku: String
    var category: String
    var price: Double
    var stockQuantity: Int
    var lowStockThreshold: Int
    var imageUrl: String?
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date
    
    init(from product: Product) {
        self.id = product.id
        self.storeId = product.storeId
        self.name = product.name
        self.sku = product.sku
        self.category = product.category
        self.price = NSDecimalNumber(decimal: product.price).doubleValue
        self.stockQuantity = product.stockQuantity
        self.lowStockThreshold = product.lowStockThreshold
        self.imageUrl = product.imageUrl
        self.createdAt = product.createdAt
        self.updatedAt = product.updatedAt
        self.lastSyncedAt = Date()
    }
    
    func toProduct() -> Product {
        Product(
            id: id,
            storeId: storeId,
            name: name,
            sku: sku,
            category: category,
            price: Decimal(price),
            stockQuantity: stockQuantity,
            lowStockThreshold: lowStockThreshold,
            imageUrl: imageUrl,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
    
    var isLowStock: Bool {
        stockQuantity <= lowStockThreshold
    }
}
