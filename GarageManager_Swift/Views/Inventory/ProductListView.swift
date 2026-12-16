import SwiftUI

public struct ProductListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var products: [Product] = [
        Product(name: "Dầu nhớt động cơ Motul 5W30 4L", sku: "OIL-MT-5W30", category: "Dầu nhớt", unit: "Can", unitPrice: 850_000, stockQuantity: 18, minStockAlert: 5, location: "Kệ O-01"),
        Product(name: "Lọc dầu nhớt động cơ Toyota/Lexus", sku: "FLT-TY-01", category: "Lọc phụ tùng", unit: "Cái", unitPrice: 120_000, stockQuantity: 4, minStockAlert: 10, location: "Kệ F-02"),
        Product(name: "Má phanh trước Brembo Ceramic", sku: "BRK-BR-001", category: "Hệ thống phanh", unit: "Bộ", unitPrice: 1_650_000, stockQuantity: 2, minStockAlert: 3, location: "Kệ B-04"),
        Product(name: "Nước làm mát động cơ pha sẵn 4L", sku: "CLT-PR-04", category: "Dung dịch", unit: "Can", unitPrice: 280_000, stockQuantity: 25, minStockAlert: 6, location: "Kệ C-01"),
        Product(name: "Bugi bạch kim NGK Iridium Laser", sku: "SPK-NGK-IR", category: "Đánh lửa", unit: "Cái", unitPrice: 220_000, stockQuantity: 16, minStockAlert: 8, location: "Kệ S-03")
    ]
    @State private var searchText: String = ""
    @State private var filterOnlyLowStock: Bool = false
    @State private var showingAddSheet = false
    
    public init() {}
    
    private var filteredProducts: [Product] {
        products.filter { product in
            let matchesSearch = searchText.isEmpty ||
                product.name.localizedCaseInsensitiveContains(searchText) ||
                product.sku.localizedCaseInsensitiveContains(searchText)
            let matchesLowStock = !filterOnlyLowStock || product.isLowStock
            return matchesSearch && matchesLowStock
        }
    }
    
    private var lowStockCount: Int {
        products.filter { $0.isLowStock }.count
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            AppHeaderView(
                title: "Quản Lý Sản Phẩm",
                backTitle: "Quản trị",
                backAction: {
                    dismiss()
                },
                trailingIcon: "plus.circle.fill",
                trailingAction: {
                    showingAddSheet = true
                }
            )
            
            Divider()
            
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Tìm theo tên hoặc mã SKU", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(.systemGroupedBackground))
            
            List {
                if lowStockCount > 0 {
                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "exclamationmark.octagon.fill")
                                .font(.title2)
                                .foregroundStyle(.red)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Cảnh báo tồn kho tối thiểu")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                Text("Có \(lowStockCount) mặt hàng sắp hết, cần nhập thêm")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Toggle("", isOn: $filterOnlyLowStock)
                                .labelsHidden()
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section("Danh mục vật tư & phụ tùng") {
                    ForEach(filteredProducts) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.name)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(item.unitPrice.formattedVND)
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.blue)
                            }
                            
                            HStack {
                                Text(item.sku)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color(.systemGray5))
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                                
                                Text(item.category)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                Spacer()
                                
                                if item.isLowStock {
                                    StatusBadge("Sắp hết (\(item.stockQuantity) \(item.unit))", color: .red)
                                } else {
                                    Text("Tồn: \(item.stockQuantity) \(item.unit)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            if let loc = item.location {
                                Text("Vị trí: \(loc)")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showingAddSheet) {
            AddProductSheet { newProduct in
                products.insert(newProduct, at: 0)
            }
        }
    }
}

private struct AddProductSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (Product) -> Void
    
    private let categories = [
        "Dầu nhớt",
        "Lọc phụ tùng",
        "Hệ thống phanh",
        "Dung dịch",
        "Đánh lửa",
        "Phụ tùng khác"
    ]
    
    @State private var name = ""
    @State private var sku = ""
    @State private var selectedCategory = "Lọc phụ tùng"
    @State private var unit = "Cái"
    @State private var unitPriceText = ""
    @State private var stockQuantity = 10
    @State private var minStockAlert = 5
    @State private var location = ""
    
    private var parsedPrice: Double? {
        guard let price = Double(unitPriceText.trimmingCharacters(in: .whitespacesAndNewlines)),
              price > 0 else {
            return nil
        }
        return price
    }
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !sku.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        parsedPrice != nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin sản phẩm") {
                    TextField("Tên vật tư / phụ tùng", text: $name)
                    TextField("Mã SKU (VD: FLT-TY-02)", text: $sku)
                        .textInputAutocapitalization(.characters)
                    Picker("Danh mục", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    TextField("Đơn vị tính (VD: Cái, Can, Bộ)", text: $unit)
                }
                
                Section("Tồn kho & Giá bán") {
                    TextField("Đơn giá (VNĐ)", text: $unitPriceText)
                        .keyboardType(.numberPad)
                    Stepper("Số lượng tồn: \(stockQuantity)", value: $stockQuantity, in: 0...1000)
                    Stepper("Cảnh báo tối thiểu: \(minStockAlert)", value: $minStockAlert, in: 1...100)
                    TextField("Vị trí kệ (không bắt buộc)", text: $location)
                }
            }
            .navigationTitle("Thêm sản phẩm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        guard let price = parsedPrice else { return }
                        let trimmedUnit = unit.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)
                        let newProduct = Product(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            sku: sku.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                            category: selectedCategory,
                            unit: trimmedUnit.isEmpty ? "Cái" : trimmedUnit,
                            unitPrice: price,
                            stockQuantity: stockQuantity,
                            minStockAlert: minStockAlert,
                            location: trimmedLocation.isEmpty ? nil : trimmedLocation
                        )
                        onSave(newProduct)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ProductListView()
    }
}
