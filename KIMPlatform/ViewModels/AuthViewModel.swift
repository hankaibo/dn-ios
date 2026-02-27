//
//  AuthViewModel.swift
//  KIMPlatform
//
//  ViewModel for authentication state management
//

import Foundation
import SwiftUI

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let authService = AuthService.shared
    
    init() {
        // Check for existing token on initialization
        checkAuthStatus()
    }
    
    // MARK: - Public Methods
    
    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await authService.login(email: email, password: password)
            
            // Update state on successful login
            isAuthenticated = true
            currentUser = response.user
        } catch let error as APIError {
            errorMessage = error.localizedDescription
            isAuthenticated = false
            currentUser = nil
        } catch {
            errorMessage = "An unexpected error occurred"
            isAuthenticated = false
            currentUser = nil
        }
        
        isLoading = false
    }
    
    func logout() {
        authService.logout()
        isAuthenticated = false
        currentUser = nil
        errorMessage = nil
    }
    
    func refreshTokenIfNeeded() async {
        guard isAuthenticated else { return }
        
        do {
            _ = try await authService.refreshToken()
        } catch {
            // If refresh fails, log out the user
            logout()
        }
    }
    
    // MARK: - Private Methods
    
    private func checkAuthStatus() {
        isAuthenticated = authService.isAuthenticated()
        currentUser = authService.getCurrentUser()
    }
}
