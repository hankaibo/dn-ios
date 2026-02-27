//
//  RoleBasedAccess.swift
//  KIMPlatform
//
//  Utilities for role-based access control
//

import SwiftUI

// View modifier to restrict access based on user role
struct RoleRestricted: ViewModifier {
    @EnvironmentObject var authViewModel: AuthViewModel
    let allowedRoles: [UserRole]
    let fallbackView: AnyView
    
    func body(content: Content) -> some View {
        if let user = authViewModel.currentUser, allowedRoles.contains(user.role) {
            content
        } else {
            fallbackView
        }
    }
}

extension View {
    /// Restricts view access to specific roles
    /// - Parameters:
    ///   - roles: Array of allowed user roles
    ///   - fallback: View to show when access is denied
    func requireRole(_ roles: [UserRole], fallback: some View = UnauthorizedView()) -> some View {
        self.modifier(RoleRestricted(allowedRoles: roles, fallbackView: AnyView(fallback)))
    }
    
    /// Restricts view access to Store Manager only
    func managerOnly(fallback: some View = UnauthorizedView()) -> some View {
        self.requireRole([.storeManager], fallback: fallback)
    }
    
    /// Restricts view access to Store Manager and Staff
    func storeUsersOnly(fallback: some View = UnauthorizedView()) -> some View {
        self.requireRole([.storeManager, .storeStaff], fallback: fallback)
    }
}

// Default unauthorized view
struct UnauthorizedView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.fill")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            Text("Access Denied")
                .font(.title)
                .fontWeight(.bold)
            
            Text("You don't have permission to access this feature")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

// Helper to check if current user has specific role
extension AuthViewModel {
    func hasRole(_ role: UserRole) -> Bool {
        return currentUser?.role == role
    }
    
    func hasAnyRole(_ roles: [UserRole]) -> Bool {
        guard let userRole = currentUser?.role else { return false }
        return roles.contains(userRole)
    }
    
    var isManager: Bool {
        return hasRole(.storeManager)
    }
    
    var isStaff: Bool {
        return hasRole(.storeStaff)
    }
    
    var isPlatformAdmin: Bool {
        return hasRole(.platformAdmin)
    }
}
