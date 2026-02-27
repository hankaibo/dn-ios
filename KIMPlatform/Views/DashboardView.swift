//
//  DashboardView.swift
//  KIMPlatform
//
//  Dashboard home screen with role-based navigation
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Welcome header
                VStack(spacing: 8) {
                    Text("Welcome to KIM Platform")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    if let user = authViewModel.currentUser {
                        Text(user.email)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        RoleBadge(role: user.role)
                    }
                }
                .padding(.top, 20)
                
                Spacer()
                
                // Quick stats or info section
                VStack(spacing: 16) {
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Inventory Management")
                        .font(.headline)
                    
                    Text("Use the tabs below to navigate through the app")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Spacer()
                
                // Logout button
                Button(action: {
                    authViewModel.logout()
                }) {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("Logout")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("Dashboard")
        }
    }
}

// Role badge component
struct RoleBadge: View {
    let role: UserRole
    
    var roleDisplayName: String {
        switch role {
        case .platformAdmin:
            return "Platform Admin"
        case .storeManager:
            return "Store Manager"
        case .storeStaff:
            return "Store Staff"
        }
    }
    
    var roleColor: Color {
        switch role {
        case .platformAdmin:
            return .purple
        case .storeManager:
            return .blue
        case .storeStaff:
            return .green
        }
    }
    
    var body: some View {
        Text(roleDisplayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(roleColor.opacity(0.2))
            .foregroundColor(roleColor)
            .cornerRadius(12)
    }
}

#Preview {
    DashboardView()
        .environmentObject(AuthViewModel())
}
