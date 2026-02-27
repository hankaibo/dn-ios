# KIM Platform - iOS App

Native iOS application for KIM Platform inventory management system.

## Overview

This is the iOS mobile application for Store Managers and Store Staff to manage inventory, record transactions, and view analytics for their clothing stores.

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+

## Project Structure

```
KIMPlatform/
├── KIMPlatformApp.swift          # App entry point
├── ContentView.swift              # Root view with auth routing
├── Models/                        # Data models
│   ├── User.swift
│   ├── Store.swift
│   ├── Product.swift
│   └── Transaction.swift
├── ViewModels/                    # MVVM ViewModels
│   ├── AuthViewModel.swift
│   ├── ProductViewModel.swift
│   ├── TransactionViewModel.swift
│   └── AnalyticsViewModel.swift
├── Views/                         # SwiftUI Views
│   ├── Auth/
│   │   └── LoginView.swift
│   ├── Manager/
│   │   ├── DashboardView.swift
│   │   ├── ProductListView.swift
│   │   ├── ProductDetailView.swift
│   │   ├── TransactionListView.swift
│   │   └── AnalyticsView.swift
│   └── Staff/
│       ├── QuickEntryView.swift
│       └── TransactionFormView.swift
├── Services/                      # Business logic services
│   ├── APIService.swift
│   ├── AuthService.swift
│   └── StorageService.swift
├── Utilities/                     # Helper utilities
│   ├── KeychainHelper.swift
│   └── Extensions.swift
├── Assets.xcassets/              # App assets
└── Info.plist                    # App configuration
```

## Architecture

The app follows the MVVM (Model-View-ViewModel) architecture pattern:

- **Models**: Data structures matching backend API responses
- **ViewModels**: Business logic and state management using `@Published` properties
- **Views**: SwiftUI views that observe ViewModels
- **Services**: Reusable services for API calls, authentication, and storage

## Features

### For Store Managers
- Complete product management (CRUD operations)
- Transaction recording (incoming inventory and sales)
- Transaction history with filtering
- Analytics and reporting dashboard
- Inventory value and turnover tracking

### For Store Staff
- Quick entry interface for transactions
- Simplified product selection
- Basic transaction recording only

## Configuration

### Network Permissions

The app requires network access to communicate with the backend API. Network permissions are configured in `Info.plist`:

- `NSAppTransportSecurity`: Configured to allow localhost connections for development
- `NSCameraUsageDescription`: Required for taking product photos
- `NSPhotoLibraryUsageDescription`: Required for selecting product images

### API Endpoint

The API base URL is configured in `APIService.swift`. Update this for production deployment:

```swift
private let baseURL = "http://localhost:3000/api"  // Development
// private let baseURL = "https://api.kimplatform.com/api"  // Production
```

## Security

- JWT tokens stored securely in iOS Keychain
- All API requests use HTTPS in production
- Role-based access control enforced at API level
- Biometric authentication support (to be implemented)

## Development Setup

1. Open `KIMPlatform.xcodeproj` in Xcode
2. Select your development team in project settings
3. Build and run on simulator or device
4. Ensure backend API is running at configured endpoint

## Testing

- Unit tests for ViewModels and Services (to be implemented)
- UI tests for critical user flows (to be implemented)
- Snapshot tests for UI components (to be implemented)

## Dependencies

Currently using native iOS frameworks only:
- SwiftUI for UI
- Foundation for networking
- Security for Keychain access

Additional packages may be added via Swift Package Manager as needed.

## Next Steps

The following tasks are planned for implementation:
1. Authentication layer with JWT token management
2. Product management features
3. Transaction recording functionality
4. Analytics and reporting views
5. Role-based navigation
6. Comprehensive testing

## License

Proprietary - KIM Platform
