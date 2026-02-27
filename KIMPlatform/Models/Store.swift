//
//  Store.swift
//  KIMPlatform
//
//  Model representing a store in the system
//

import Foundation

enum PaymentStatus: String, Codable {
    case trial
    case active
    case suspended
    case cancelled
}

struct Store: Codable, Identifiable {
    let id: String
    let name: String
    let ownerId: String
    let isActive: Bool
    let paymentStatus: PaymentStatus
    let createdAt: Date
    let updatedAt: Date
}
