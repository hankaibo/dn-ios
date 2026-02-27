//
//  AnalyticsViewModel.swift
//  KIMPlatform
//
//  ViewModel for analytics and reporting
//

import Foundation
import SwiftUI

@MainActor
class AnalyticsViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var inventoryAnalytics: InventoryAnalytics?
    @Published var salesAnalytics: SalesAnalytics?
    @Published var isLoadingInventory = false
    @Published var isLoadingSales = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    
    private let apiService = APIService.shared
    private var inventoryCacheTimestamp: Date?
    private var salesCacheTimestamp: Date?
    private let cacheValidityDuration: TimeInterval = 300 // 5 minutes
    
    // MARK: - Public Methods
    
    /// Fetch inventory analytics with caching
    func fetchInventoryAnalytics(forceRefresh: Bool = false) async {
        // Check cache validity
        if !forceRefresh, let timestamp = inventoryCacheTimestamp,
           Date().timeIntervalSince(timestamp) < cacheValidityDuration,
           inventoryAnalytics != nil {
            // Use cached data
            return
        }
        
        isLoadingInventory = true
        errorMessage = nil
        
        do {
            let analytics: InventoryAnalytics = try await apiService.request(
                endpoint: "/analytics/inventory",
                method: "GET"
            )
            
            inventoryAnalytics = analytics
            inventoryCacheTimestamp = Date()
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "Failed to fetch inventory analytics"
        }
        
        isLoadingInventory = false
    }
    
    /// Fetch sales analytics with optional date range and period
    func fetchSalesAnalytics(query: AnalyticsQuery = AnalyticsQuery(startDate: nil, endDate: nil, period: .daily), forceRefresh: Bool = false) async {
        // Check cache validity
        if !forceRefresh, let timestamp = salesCacheTimestamp,
           Date().timeIntervalSince(timestamp) < cacheValidityDuration,
           salesAnalytics != nil {
            // Use cached data
            return
        }
        
        isLoadingSales = true
        errorMessage = nil
        
        do {
            // Build endpoint with query parameters
            var endpoint = "/analytics/sales"
            let queryItems = query.toQueryItems()
            
            if !queryItems.isEmpty {
                let queryString = queryItems
                    .map { "\($0.name)=\($0.value ?? "")" }
                    .joined(separator: "&")
                endpoint += "?\(queryString)"
            }
            
            let analytics: SalesAnalytics = try await apiService.request(
                endpoint: endpoint,
                method: "GET"
            )
            
            salesAnalytics = analytics
            salesCacheTimestamp = Date()
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "Failed to fetch sales analytics"
        }
        
        isLoadingSales = false
    }
    
    /// Fetch profit analysis (uses sales analytics endpoint)
    func fetchProfitAnalysis(query: AnalyticsQuery = AnalyticsQuery(startDate: nil, endDate: nil, period: .daily)) async {
        isLoadingSales = true
        errorMessage = nil
        
        do {
            // Build endpoint with query parameters
            var endpoint = "/analytics/profit"
            let queryItems = query.toQueryItems()
            
            if !queryItems.isEmpty {
                let queryString = queryItems
                    .map { "\($0.name)=\($0.value ?? "")" }
                    .joined(separator: "&")
                endpoint += "?\(queryString)"
            }
            
            let analytics: SalesAnalytics = try await apiService.request(
                endpoint: endpoint,
                method: "GET"
            )
            
            salesAnalytics = analytics
            salesCacheTimestamp = Date()
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "Failed to fetch profit analysis"
        }
        
        isLoadingSales = false
    }
    
    /// Refresh all analytics data
    func refreshAll(query: AnalyticsQuery = AnalyticsQuery(startDate: nil, endDate: nil, period: .daily)) async {
        await fetchInventoryAnalytics(forceRefresh: true)
        await fetchSalesAnalytics(query: query, forceRefresh: true)
    }
    
    /// Clear cached data
    func clearCache() {
        inventoryAnalytics = nil
        salesAnalytics = nil
        inventoryCacheTimestamp = nil
        salesCacheTimestamp = nil
    }
    
    // MARK: - Computed Properties
    
    var isCacheValid: Bool {
        guard let timestamp = inventoryCacheTimestamp else { return false }
        return Date().timeIntervalSince(timestamp) < cacheValidityDuration
    }
}
