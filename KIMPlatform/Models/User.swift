//
//  User.swift
//  KIMPlatform
//
//  Model representing a user in the system
//

import Foundation

enum UserRole: String, Codable {
    case platformAdmin = "platform_admin"
    case storeManager = "store_manager"
    case storeStaff = "store_staff"
}

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let role: UserRole
    let storeId: String?
    let createdAt: Date
    let updatedAt: Date
}
