//
//  TransactionViewModel.swift
//  KIMPlatform
//
//  ViewModel for transaction management
//

import Foundation
import SwiftUI
import SwiftData

@MainActor
class TransactionViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentPage = 1
    @Published var totalPages = 1
    @Published var hasMorePages = false
    
    private let apiService = APIService.shared
    private let itemsPerPage = 20
    
    // MARK: - Public Methods
    
    /// Create a new transaction
    func createTransaction(
        productId: String,
        type: TransactionType,
        quantity: Int,
        unitPrice: Decimal,
        notes: String?
    ) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        let request = CreateTransactionRequest(
            productId: productId,
            type: type,
            quantity: quantity,
            unitPrice: unitPrice,
            notes: notes
        )
        
        do {
            let transaction: Transaction = try await apiService.request(
                endpoint: "/transactions",
                method: "POST",
                body: request,
                requiresAuth: true
            )
            
            // Add to local list
            transactions.insert(transaction, at: 0)
            
            isLoading = false
            return true
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        } catch {
            errorMessage = "An unexpected error occurred"
            isLoading = false
            return false
        }
    }
    
    /// Fetch transaction history with optional filters
    func fetchTransactions(
        page: Int = 1,
        startDate: Date? = nil,
        endDate: Date? = nil,
        type: TransactionType? = nil,
        productId: String? = nil,
        append: Bool = false
    ) async {
        isLoading = true
        errorMessage = nil
        
        var queryParams = TransactionQueryParams()
        queryParams.page = page
        queryParams.limit = itemsPerPage
        queryParams.startDate = startDate
        queryParams.endDate = endDate
        queryParams.type = type
        queryParams.productId = productId
        
        let queryItems = queryParams.toQueryItems()
        let queryString = queryItems.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&")
        let endpoint = "/transactions?\(queryString)"
        
        do {
            let response: TransactionListResponse = try await apiService.request(
                endpoint: endpoint,
                method: "GET",
                requiresAuth: true
            )
            
            if append {
                transactions.append(contentsOf: response.transactions)
            } else {
                transactions = response.transactions
            }
            
            currentPage = response.page
            totalPages = (response.total + itemsPerPage - 1) / itemsPerPage
            hasMorePages = currentPage < totalPages
            
            isLoading = false
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isLoading = false
        } catch {
            errorMessage = "An unexpected error occurred"
            isLoading = false
        }
    }
    
    /// Load next page of transactions
    func loadNextPage(
        startDate: Date? = nil,
        endDate: Date? = nil,
        type: TransactionType? = nil,
        productId: String? = nil
    ) async {
        guard hasMorePages && !isLoading else { return }
        
        await fetchTransactions(
            page: currentPage + 1,
            startDate: startDate,
            endDate: endDate,
            type: type,
            productId: productId,
            append: true
        )
    }
    
    /// Refresh transaction list
    func refresh(
        startDate: Date? = nil,
        endDate: Date? = nil,
        type: TransactionType? = nil,
        productId: String? = nil
    ) async {
        await fetchTransactions(
            page: 1,
            startDate: startDate,
            endDate: endDate,
            type: type,
            productId: productId,
            append: false
        )
    }
    
    /// Get transaction by ID
    func getTransaction(id: String) async -> Transaction? {
        do {
            let transaction: Transaction = try await apiService.request(
                endpoint: "/transactions/\(id)",
                method: "GET",
                requiresAuth: true
            )
            return transaction
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
    
    /// Clear error message
    func clearError() {
        errorMessage = nil
    }
}
