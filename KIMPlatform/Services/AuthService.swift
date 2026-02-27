//
//  AuthService.swift
//  KIMPlatform
//
//  Service for authentication operations
//

import Foundation

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct LoginResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let user: User
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

struct RefreshTokenResponse: Codable {
    let accessToken: String
}

class AuthService {
    static let shared = AuthService()
    
    private let apiService = APIService.shared
    private let keychainHelper = KeychainHelper.shared
    
    private init() {}
    
    // MARK: - Public Methods
    
    func login(email: String, password: String) async throws -> LoginResponse {
        let request = LoginRequest(email: email, password: password)
        
        let response: LoginResponse = try await apiService.request(
            endpoint: "/auth/login",
            method: "POST",
            body: request,
            requiresAuth: false
        )
        
        // Store tokens in Keychain
        try keychainHelper.save(key: "accessToken", value: response.accessToken)
        try keychainHelper.save(key: "refreshToken", value: response.refreshToken)
        
        // Store user data
        if let userData = try? JSONEncoder().encode(response.user),
           let userString = String(data: userData, encoding: .utf8) {
            try keychainHelper.save(key: "currentUser", value: userString)
        }
        
        return response
    }
    
    func refreshToken() async throws -> String {
        guard let refreshToken = try keychainHelper.get(key: "refreshToken") else {
            throw APIError.unauthorized
        }
        
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        
        let response: RefreshTokenResponse = try await apiService.request(
            endpoint: "/auth/refresh",
            method: "POST",
            body: request,
            requiresAuth: false
        )
        
        // Update access token in Keychain
        try keychainHelper.save(key: "accessToken", value: response.accessToken)
        
        return response.accessToken
    }
    
    func logout() {
        // Clear all tokens and user data from Keychain
        try? keychainHelper.delete(key: "accessToken")
        try? keychainHelper.delete(key: "refreshToken")
        try? keychainHelper.delete(key: "currentUser")
    }
    
    func getCurrentUser() -> User? {
        guard let userString = try? keychainHelper.get(key: "currentUser"),
              let userData = userString?.data(using: .utf8) else {
            return nil
        }
        
        return try? JSONDecoder().decode(User.self, from: userData)
    }
    
    func isAuthenticated() -> Bool {
        return (try? keychainHelper.get(key: "accessToken")) != nil
    }
}
