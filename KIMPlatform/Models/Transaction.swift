//
//  Transaction.swift
//  KIMPlatform
//
//  Model representing a transaction in the system
//

import Foundation
import SwiftData

enum TransactionType: String, Codable {
    case incoming = "incoming"
    case sale = "sale"
}

struct Transaction: Codable, Identifiable {
    let id: String
    let storeId: String
    let productId: String
    let userId: String
    let type: TransactionType
    let quantity: Int
    let unitPrice: Decimal
    let totalAmount: Decimal
    let notes: String?
    let createdAt: Date
    
    // Computed property for display
    var typeDisplayName: String {
        switch type {
        case .incoming:
            return "Incoming"
        case .sale:
            return "Sale"
        }
    }
}

// MARK: - DTOs

struct CreateTransactionRequest: Codable {
    let productId: String
    let type: TransactionType
    let quantity: Int
    let unitPrice: Decimal
    let notes: String?
    
    var totalAmount: Decimal {
        Decimal(quantity) * unitPrice
    }
}

struct TransactionListResponse: Codable {
    let transactions: [Transaction]
    let total: Int
    let page: Int
    let limit: Int
}

struct TransactionQueryParams {
    var page: Int = 1
    var limit: Int = 20
    var startDate: Date?
    var endDate: Date?
    var type: TransactionType?
    var productId: String?
    
    func toQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        
        if let startDate = startDate {
            let formatter = ISO8601DateFormatter()
            items.append(URLQueryItem(name: "startDate", value: formatter.string(from: startDate)))
        }
        
        if let endDate = endDate {
            let formatter = ISO8601DateFormatter()
            items.append(URLQueryItem(name: "endDate", value: formatter.string(from: endDate)))
        }
        
        if let type = type {
            items.append(URLQueryItem(name: "type", value: type.rawValue))
        }
        
        if let productId = productId {
            items.append(URLQueryItem(name: "productId", value: productId))
        }
        
        return items
    }
}

// MARK: - SwiftData Model for Local Caching

@Model
final class CachedTransaction {
    @Attribute(.unique) var id: String
    var storeId: String
    var productId: String
    var userId: String
    var typeRawValue: String
    var quantity: Int
    var unitPrice: Double
    var totalAmount: Double
    var notes: String?
    var createdAt: Date
    var lastSyncedAt: Date
    
    init(from transaction: Transaction) {
        self.id = transaction.id
        self.storeId = transaction.storeId
        self.productId = transaction.productId
        self.userId = transaction.userId
        self.typeRawValue = transaction.type.rawValue
        self.quantity = transaction.quantity
        self.unitPrice = NSDecimalNumber(decimal: transaction.unitPrice).doubleValue
        self.totalAmount = NSDecimalNumber(decimal: transaction.totalAmount).doubleValue
        self.notes = transaction.notes
        self.createdAt = transaction.createdAt
        self.lastSyncedAt = Date()
    }
    
    func toTransaction() -> Transaction {
        Transaction(
            id: id,
            storeId: storeId,
            productId: productId,
            userId: userId,
            type: TransactionType(rawValue: typeRawValue) ?? .sale,
            quantity: quantity,
            unitPrice: Decimal(unitPrice),
            totalAmount: Decimal(totalAmount),
            notes: notes,
            createdAt: createdAt
        )
    }
    
    var type: TransactionType {
        TransactionType(rawValue: typeRawValue) ?? .sale
    }
}
