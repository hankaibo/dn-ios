//
//  DashboardView.swift
//  KIMPlatform
//
//  Main dashboard for Store Manager
//

import SwiftUI

struct DashboardView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Manager Dashboard")
                    .font(.largeTitle)
                
                // Will be implemented in later tasks
                Text("Dashboard content will be implemented here")
                    .foregroundColor(.gray)
            }
            .navigationTitle("Dashboard")
        }
    }
}

#Preview {
    DashboardView()
}
