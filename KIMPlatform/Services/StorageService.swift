//
//  StorageService.swift
//  KIMPlatform
//
//  Service for handling image uploads and storage
//

import Foundation
import UIKit

struct UploadImageResponse: Codable {
    let url: String
    let key: String
}

class StorageService {
    static let shared = StorageService()
    
    private let apiService = APIService.shared
    
    private init() {}
    
    // Upload image from Data
    func uploadImage(data: Data) async throws -> String {
        // Create multipart form data
        let boundary = UUID().uuidString
        var body = Data()
        
        // Add image data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        // Create request
        guard let url = URL(string: "http://localhost:3000/api/storage/upload") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // Add authentication token
        if let token = try? KeychainHelper.shared.get(key: "accessToken") {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        } else {
            throw APIError.unauthorized
        }
        
        request.httpBody = body
        
        // Perform request
        let (responseData, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            throw APIError.serverError("Upload failed with status \(httpResponse.statusCode)")
        }
        
        // Decode response
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let uploadResponse = try decoder.decode(UploadImageResponse.self, from: responseData)
        
        return uploadResponse.url
    }
    
    // Upload image from UIImage
    func uploadImage(_ image: UIImage) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw APIError.serverError("Failed to convert image to data")
        }
        
        return try await uploadImage(data: imageData)
    }
    
    // Delete image by key
    func deleteImage(key: String) async throws {
        try await apiService.requestWithoutResponse(
            endpoint: "/storage/\(key)",
            method: "DELETE"
        )
    }
}
