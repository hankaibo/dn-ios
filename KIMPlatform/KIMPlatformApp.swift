//
//  KIMPlatformApp.swift
//  KIMPlatform
//
//  Created for KIM Platform - Inventory Management System
//

import SwiftUI
import SwiftData

@main
struct KIMPlatformApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    
    // SwiftData model container for local caching
    let modelContainer: ModelContainer
    
    init() {
        do {
            modelContainer = try ModelContainer(for: CachedProduct.self)
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .modelContainer(modelContainer)
        }
    }
}
