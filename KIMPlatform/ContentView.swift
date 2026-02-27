//
//  ContentView.swift
//  KIMPlatform
//
//  Created for KIM Platform - Inventory Management System
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                // Main app view will be implemented in later tasks
                MainAppView()
            } else {
                LoginView()
            }
        }
    }
}

// Main app view with role-based navigation
struct MainAppView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if let user = authViewModel.currentUser {
                switch user.role {
                case .storeManager:
                    ManagerTabView()
                case .storeStaff:
                    StaffTabView()
                case .platformAdmin:
                    // Platform admin uses web admin, show message
                    PlatformAdminView()
                }
            } else {
                // Fallback if user is nil
                Text("Loading...")
            }
        }
    }
}

// View for platform admin users (they should use web admin)
struct PlatformAdminView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 80))
                    .foregroundColor(.purple)
                
                Text("Platform Admin")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Please use the Web Admin portal to manage the platform")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Spacer()
                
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
            .padding()
            .navigationTitle("KIM Platform")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
