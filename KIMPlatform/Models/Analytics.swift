//
//  Analytics.swift
//  KIMPlatform
//
//  Models for analytics data
//

import Foundation

// MARK: - Inventory Analytics

struct ProductAnalytics: Codable, Identifiable {
    let productId: String
    let productName: String
    let sku: String
    let currentStock: Int
    let inventoryValue: Decimal
    let turnoverRate: Double
    let isLowStock: Bool
    let isOutOfStock: Bool
    
    var id: String { productId }
}

struct InventoryAnalytics: Codable {
    let totalInventoryValue: Decimal
    let totalProducts: Int
    let lowStockProducts: Int
    let outOfStockProducts: Int
    let averageTurnoverRate: Double
    let productAnalytics: [ProductAnalytics]
}

// MARK: - Sales Analytics

struct SalesTrend: Codable, Identifiable {
    let date: String
    let revenue: Decimal
    let cost: Decimal
    let profit: Decimal
    let salesCount: Int
    
    var id: String { date }
}

struct TopProduct: Codable, Identifiable {
    let productId: String
    let productName: String
    let sku: String
    let totalRevenue: Decimal
    let totalQuantitySold: Int
    let profitMargin: Double
    
    var id: String { productId }
}

struct SalesAnalytics: Codable {
    let totalRevenue: Decimal
    let totalCost: Decimal
    let totalProfit: Decimal
    let profitMargin: Double
    let totalSales: Int
    let averageSaleValue: Decimal
    let salesTrends: [SalesTrend]
    let topProducts: [TopProduct]
}

// MARK: - Query Parameters

enum TimePeriod: String, Codable, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    
    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        }
    }
}

struct AnalyticsQuery {
    let startDate: Date?
    let endDate: Date?
    let period: TimePeriod?
    
    func toQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        
        if let startDate = startDate {
            items.append(URLQueryItem(name: "startDate", value: dateFormatter.string(from: startDate)))
        }
        
        if let endDate = endDate {
            items.append(URLQueryItem(name: "endDate", value: dateFormatter.string(from: endDate)))
        }
        
        if let period = period {
            items.append(URLQueryItem(name: "period", value: period.rawValue))
        }
        
        return items
    }
}
