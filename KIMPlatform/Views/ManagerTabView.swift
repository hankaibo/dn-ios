//
//  ManagerTabView.swift
//  KIMPlatform
//
//  Tab-based navigation for Store Manager role
//

import SwiftUI

struct ManagerTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard tab
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(0)
            
            // Products tab
            ProductListView()
                .tabItem {
                    Label("Products", systemImage: "shippingbox.fill")
                }
                .tag(1)
            
            // Transactions tab
            TransactionListView()
                .tabItem {
                    Label("Transactions", systemImage: "list.bullet.rectangle")
                }
                .tag(2)
            
            // Analytics tab
            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.bar.fill")
                }
                .tag(3)
        }
    }
}

#Preview {
    ManagerTabView()
        .environmentObject(AuthViewModel())
}
