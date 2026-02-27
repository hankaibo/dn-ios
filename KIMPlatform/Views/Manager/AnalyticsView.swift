//
//  AnalyticsView.swift
//  KIMPlatform
//
//  Analytics dashboard for Store Manager
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var selectedPeriod: TimePeriod = .daily
    @State private var startDate = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
    @State private var endDate = Date()
    @State private var showingDatePicker = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Check if user is Manager
                    if authViewModel.currentUser?.role != .storeManager {
                        accessDeniedView
                    } else {
                        // Date Range Picker
                        dateRangeSection
                        
                        // Inventory Analytics Section
                        inventorySection
                        
                        // Sales Analytics Section
                        salesSection
                        
                        // Profit Margin Section
                        profitSection
                        
                        // Top Products Section
                        topProductsSection
                    }
                }
                .padding()
            }
            .navigationTitle("Analytics")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await refreshData()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoadingInventory || viewModel.isLoadingSales)
                }
            }
            .task {
                await loadData()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Access Denied View
    
    private var accessDeniedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            Text("Access Denied")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Analytics are only available to Store Managers")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    // MARK: - Date Range Section
    
    private var dateRangeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time Period")
                .font(.headline)
            
            // Period Picker
            Picker("Period", selection: $selectedPeriod) {
                ForEach(TimePeriod.allCases, id: \.self) { period in
                    Text(period.displayName).tag(period)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: selectedPeriod) { _, _ in
                Task {
                    await refreshData()
                }
            }
            
            // Date Range Display
            HStack {
                VStack(alignment: .leading) {
                    Text("From")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(startDate, style: .date)
                        .font(.subheadline)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.secondary)
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("To")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(endDate, style: .date)
                        .font(.subheadline)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .onTapGesture {
                showingDatePicker = true
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .sheet(isPresented: $showingDatePicker) {
            DateRangePickerView(startDate: $startDate, endDate: $endDate) {
                Task {
                    await refreshData()
                }
            }
        }
    }
    
    // MARK: - Inventory Section
    
    private var inventorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Inventory Overview")
                .font(.headline)
            
            if viewModel.isLoadingInventory {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if let inventory = viewModel.inventoryAnalytics {
                VStack(spacing: 16) {
                    // Key Metrics
                    HStack(spacing: 12) {
                        MetricCard(
                            title: "Total Value",
                            value: formatCurrency(inventory.totalInventoryValue),
                            icon: "dollarsign.circle.fill",
                            color: .blue
                        )
                        
                        MetricCard(
                            title: "Products",
                            value: "\(inventory.totalProducts)",
                            icon: "shippingbox.fill",
                            color: .green
                        )
                    }
                    
                    HStack(spacing: 12) {
                        MetricCard(
                            title: "Low Stock",
                            value: "\(inventory.lowStockProducts)",
                            icon: "exclamationmark.triangle.fill",
                            color: .orange
                        )
                        
                        MetricCard(
                            title: "Out of Stock",
                            value: "\(inventory.outOfStockProducts)",
                            icon: "xmark.circle.fill",
                            color: .red
                        )
                    }
                    
                    // Turnover Rate
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Average Turnover Rate")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Text(String(format: "%.2f", inventory.averageTurnoverRate))
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("times/year")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            } else {
                Text("No inventory data available")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    // MARK: - Sales Section
    
    private var salesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sales Performance")
                .font(.headline)
            
            if viewModel.isLoadingSales {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if let sales = viewModel.salesAnalytics {
                VStack(spacing: 16) {
                    // Key Metrics
                    HStack(spacing: 12) {
                        MetricCard(
                            title: "Revenue",
                            value: formatCurrency(sales.totalRevenue),
                            icon: "chart.line.uptrend.xyaxis",
                            color: .green
                        )
                        
                        MetricCard(
                            title: "Sales",
                            value: "\(sales.totalSales)",
                            icon: "cart.fill",
                            color: .blue
                        )
                    }
                    
                    HStack(spacing: 12) {
                        MetricCard(
                            title: "Avg Sale",
                            value: formatCurrency(sales.averageSaleValue),
                            icon: "chart.bar.fill",
                            color: .purple
                        )
                        
                        MetricCard(
                            title: "Profit",
                            value: formatCurrency(sales.totalProfit),
                            icon: "banknote.fill",
                            color: .orange
                        )
                    }
                    
                    // Sales Trend Chart
                    if !sales.salesTrends.isEmpty {
                        salesTrendChart(trends: sales.salesTrends)
                    }
                }
            } else {
                Text("No sales data available")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    // MARK: - Profit Section
    
    private var profitSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Profit Analysis")
                .font(.headline)
            
            if let sales = viewModel.salesAnalytics {
                VStack(spacing: 16) {
                    // Profit Margin Gauge
                    VStack(spacing: 8) {
                        Text("Profit Margin")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ZStack {
                            Circle()
                                .stroke(Color(.systemGray5), lineWidth: 20)
                                .frame(width: 150, height: 150)
                            
                            Circle()
                                .trim(from: 0, to: min(sales.profitMargin / 100, 1.0))
                                .stroke(
                                    profitMarginColor(sales.profitMargin),
                                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                                )
                                .frame(width: 150, height: 150)
                                .rotationEffect(.degrees(-90))
                            
                            VStack {
                                Text(String(format: "%.1f%%", sales.profitMargin))
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text("Margin")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Cost Breakdown
                    VStack(spacing: 8) {
                        HStack {
                            Text("Revenue")
                            Spacer()
                            Text(formatCurrency(sales.totalRevenue))
                                .fontWeight(.semibold)
                        }
                        
                        HStack {
                            Text("Cost")
                            Spacer()
                            Text(formatCurrency(sales.totalCost))
                                .foregroundColor(.red)
                        }
                        
                        Divider()
                        
                        HStack {
                            Text("Profit")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(formatCurrency(sales.totalProfit))
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    // MARK: - Top Products Section
    
    private var topProductsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Products")
                .font(.headline)
            
            if let sales = viewModel.salesAnalytics, !sales.topProducts.isEmpty {
                VStack(spacing: 8) {
                    ForEach(sales.topProducts.prefix(5)) { product in
                        TopProductRow(product: product)
                    }
                }
            } else {
                Text("No product data available")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    // MARK: - Sales Trend Chart
    
    private func salesTrendChart(trends: [SalesTrend]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sales Trend")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Chart(trends) { trend in
                LineMark(
                    x: .value("Date", trend.date),
                    y: .value("Revenue", NSDecimalNumber(decimal: trend.revenue).doubleValue)
                )
                .foregroundStyle(.blue)
                .interpolationMethod(.catmullRom)
                
                AreaMark(
                    x: .value("Date", trend.date),
                    y: .value("Revenue", NSDecimalNumber(decimal: trend.revenue).doubleValue)
                )
                .foregroundStyle(.blue.opacity(0.1))
                .interpolationMethod(.catmullRom)
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: selectedPeriod == .daily ? .day : .month)) { _ in
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let doubleValue = value.as(Double.self) {
                            Text(formatCurrencyShort(Decimal(doubleValue)))
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    // MARK: - Helper Methods
    
    private func loadData() async {
        let query = AnalyticsQuery(
            startDate: startDate,
            endDate: endDate,
            period: selectedPeriod
        )
        
        await viewModel.fetchInventoryAnalytics()
        await viewModel.fetchSalesAnalytics(query: query)
    }
    
    private func refreshData() async {
        let query = AnalyticsQuery(
            startDate: startDate,
            endDate: endDate,
            period: selectedPeriod
        )
        
        await viewModel.refreshAll(query: query)
    }
    
    private func formatCurrency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "$0.00"
    }
    
    private func formatCurrencyShort(_ value: Decimal) -> String {
        let doubleValue = NSDecimalNumber(decimal: value).doubleValue
        
        if doubleValue >= 1000 {
            return String(format: "$%.1fK", doubleValue / 1000)
        } else {
            return String(format: "$%.0f", doubleValue)
        }
    }
    
    private func profitMarginColor(_ margin: Double) -> Color {
        if margin >= 40 {
            return .green
        } else if margin >= 20 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Metric Card Component

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Top Product Row Component

struct TopProductRow: View {
    let product: TopProduct
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(product.productName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(product.sku)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatCurrency(product.totalRevenue))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("\(product.totalQuantitySold) sold")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(String(format: "%.1f%%", product.profitMargin))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(profitMarginColor(product.profitMargin))
                .cornerRadius(4)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func formatCurrency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "$0"
    }
    
    private func profitMarginColor(_ margin: Double) -> Color {
        if margin >= 40 {
            return .green
        } else if margin >= 20 {
            return .orange
        } else {
            return .red
        }
    }
}

// MARK: - Date Range Picker View

struct DateRangePickerView: View {
    @Binding var startDate: Date
    @Binding var endDate: Date
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Start Date") {
                    DatePicker("", selection: $startDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                
                Section("End Date") {
                    DatePicker("", selection: $endDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
            }
            .navigationTitle("Select Date Range")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply()
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AnalyticsView()
        .environmentObject(AuthViewModel())
}
