//
//  StaffTabView.swift
//  KIMPlatform
//
//  Simplified tab-based navigation for Store Staff role
//

import SwiftUI

struct StaffTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard tab
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(0)
            
            // Quick Entry tab (main feature for staff)
            QuickEntryView()
                .tabItem {
                    Label("Quick Entry", systemImage: "plus.circle.fill")
                }
                .tag(1)
            
            // Basic Transaction List tab (read-only)
            StaffTransactionListView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(2)
        }
    }
}

#Preview {
    StaffTabView()
        .environmentObject(AuthViewModel())
}
