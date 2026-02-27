//
//  ProductFormView.swift
//  KIMPlatform
//
//  Form for creating and editing products
//

import SwiftUI
import PhotosUI

struct ProductFormView: View {
    @ObservedObject var viewModel: ProductViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    let productToEdit: Product?
    
    @State private var name: String = ""
    @State private var sku: String = ""
    @State private var category: String = ""
    @State private var price: String = ""
    @State private var stockQuantity: String = ""
    @State private var lowStockThreshold: String = ""
    @State private var imageUrl: String = ""
    
    @State private var selectedImage: PhotosPickerItem?
    @State private var uploadedImageUrl: String?
    @State private var isUploading = false
    @State private var isSaving = false
    @State private var showingValidationError = false
    @State private var validationErrorMessage = ""
    
    var isEditMode: Bool {
        productToEdit != nil
    }
    
    init(viewModel: ProductViewModel, productToEdit: Product? = nil) {
        self.viewModel = viewModel
        self.productToEdit = productToEdit
        
        if let product = productToEdit {
            _name = State(initialValue: product.name)
            _sku = State(initialValue: product.sku)
            _category = State(initialValue: product.category)
            _price = State(initialValue: String(format: "%.2f", NSDecimalNumber(decimal: product.price).doubleValue))
            _stockQuantity = State(initialValue: String(product.stockQuantity))
            _lowStockThreshold = State(initialValue: String(product.lowStockThreshold))
            _imageUrl = State(initialValue: product.imageUrl ?? "")
        }
    }

    
    var body: some View {
        NavigationStack {
            Form {
                // Role check - only managers can create/edit products
                if authViewModel.currentUser?.role != .storeManager {
                    Section {
                        VStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .font(.largeTitle)
                                .foregroundColor(.red)
                            Text("Access Denied")
                                .font(.headline)
                            Text("Only Store Managers can create or edit products")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                } else {
                    // Image section
                    imageSection
                    
                    // Basic information
                    Section("Basic Information") {
                        TextField("Product Name", text: $name)
                            .autocapitalization(.words)
                        
                        TextField("SKU", text: $sku)
                            .autocapitalization(.allCharacters)
                            .disabled(isEditMode) // SKU cannot be changed after creation
                        
                        TextField("Category", text: $category)
                            .autocapitalization(.words)
                    }
                    
                    // Pricing
                    Section("Pricing") {
                        HStack {
                            Text("$")
                            TextField("0.00", text: $price)
                                .keyboardType(.decimalPad)
                        }
                    }
                    
                    // Inventory
                    Section("Inventory") {
                        HStack {
                            Text("Stock Quantity")
                            Spacer()
                            TextField("0", text: $stockQuantity)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 100)
                        }
                        
                        HStack {
                            Text("Low Stock Threshold")
                            Spacer()
                            TextField("0", text: $lowStockThreshold)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 100)
                        }
                    } footer: {
                        Text("You'll be notified when stock falls below the threshold")
                    }
                }
            }
            .navigationTitle(isEditMode ? "Edit Product" : "New Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                if authViewModel.currentUser?.role == .storeManager {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(isEditMode ? "Save" : "Create") {
                            Task {
                                await saveProduct()
                            }
                        }
                        .disabled(isSaving || !isFormValid)
                    }
                }
            }
            .disabled(isSaving)
            .overlay {
                if isSaving {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        ProgressView(isEditMode ? "Updating..." : "Creating...")
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(10)
                    }
                }
            }
            .alert("Validation Error", isPresented: $showingValidationError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(validationErrorMessage)
            }
        }
    }

    
    // MARK: - Image Section
    
    private var imageSection: some View {
        Section("Product Image") {
            VStack(spacing: 12) {
                // Image preview
                if let imageUrl = uploadedImageUrl ?? (isEditMode ? productToEdit?.imageUrl : nil),
                   let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ZStack {
                                Color.gray.opacity(0.2)
                                ProgressView()
                            }
                            .frame(height: 200)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .clipped()
                        case .failure:
                            ZStack {
                                Color.gray.opacity(0.2)
                                VStack {
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundColor(.gray)
                                    Text("Failed to load")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .frame(height: 200)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .cornerRadius(8)
                } else {
                    ZStack {
                        Color.gray.opacity(0.2)
                        VStack {
                            Image(systemName: "photo")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("No image selected")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(height: 200)
                    .cornerRadius(8)
                }
                
                // Image picker
                PhotosPicker(selection: $selectedImage, matching: .images) {
                    Label("Select Photo", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .onChange(of: selectedImage) { _, newValue in
                    Task {
                        await uploadImage(newValue)
                    }
                }
                
                if isUploading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Uploading image...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    
    // MARK: - Validation
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !sku.trimmingCharacters(in: .whitespaces).isEmpty &&
        !category.trimmingCharacters(in: .whitespaces).isEmpty &&
        !price.isEmpty &&
        !stockQuantity.isEmpty &&
        !lowStockThreshold.isEmpty &&
        Double(price) != nil &&
        Int(stockQuantity) != nil &&
        Int(lowStockThreshold) != nil
    }
    
    private func validateForm() -> Bool {
        // Validate name
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationErrorMessage = "Product name is required"
            showingValidationError = true
            return false
        }
        
        // Validate SKU
        guard !sku.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationErrorMessage = "SKU is required"
            showingValidationError = true
            return false
        }
        
        // Validate category
        guard !category.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationErrorMessage = "Category is required"
            showingValidationError = true
            return false
        }
        
        // Validate price
        guard let priceValue = Double(price), priceValue > 0 else {
            validationErrorMessage = "Please enter a valid price greater than 0"
            showingValidationError = true
            return false
        }
        
        // Validate stock quantity
        guard let stockValue = Int(stockQuantity), stockValue >= 0 else {
            validationErrorMessage = "Please enter a valid stock quantity"
            showingValidationError = true
            return false
        }
        
        // Validate low stock threshold
        guard let thresholdValue = Int(lowStockThreshold), thresholdValue >= 0 else {
            validationErrorMessage = "Please enter a valid low stock threshold"
            showingValidationError = true
            return false
        }
        
        return true
    }

    
    // MARK: - Actions
    
    private func saveProduct() async {
        guard validateForm() else { return }
        
        isSaving = true
        
        let priceDecimal = Decimal(string: price) ?? 0
        let stockQty = Int(stockQuantity) ?? 0
        let threshold = Int(lowStockThreshold) ?? 0
        let finalImageUrl = uploadedImageUrl ?? imageUrl
        
        let success: Bool
        
        if let product = productToEdit {
            // Update existing product
            let request = UpdateProductRequest(
                name: name != product.name ? name : nil,
                category: category != product.category ? category : nil,
                price: priceDecimal != product.price ? priceDecimal : nil,
                stockQuantity: stockQty != product.stockQuantity ? stockQty : nil,
                lowStockThreshold: threshold != product.lowStockThreshold ? threshold : nil,
                imageUrl: finalImageUrl != product.imageUrl ? finalImageUrl : nil
            )
            success = await viewModel.updateProduct(id: product.id, request: request)
        } else {
            // Create new product
            let request = CreateProductRequest(
                name: name,
                sku: sku,
                category: category,
                price: priceDecimal,
                stockQuantity: stockQty,
                lowStockThreshold: threshold,
                imageUrl: finalImageUrl.isEmpty ? nil : finalImageUrl
            )
            success = await viewModel.createProduct(request: request)
        }
        
        isSaving = false
        
        if success {
            dismiss()
        }
    }
    
    private func uploadImage(_ item: PhotosPickerItem?) async {
        guard let item = item else { return }
        
        isUploading = true
        
        do {
            // Load image data
            guard let data = try await item.loadTransferable(type: Data.self) else {
                isUploading = false
                return
            }
            
            // Upload to storage service
            let storageService = StorageService.shared
            let imageUrl = try await storageService.uploadImage(data: data)
            
            uploadedImageUrl = imageUrl
            isUploading = false
        } catch {
            print("Failed to upload image: \(error)")
            isUploading = false
        }
    }
}

#Preview {
    ProductFormView(viewModel: ProductViewModel())
        .environmentObject(AuthViewModel())
}
