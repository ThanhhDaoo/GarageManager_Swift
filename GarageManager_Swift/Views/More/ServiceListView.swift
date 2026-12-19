import SwiftUI

public struct ServiceItem: Identifiable, Sendable {
    public let id = UUID()
    public let name: String
    public let category: String
    public let estimatedDuration: String
    public let price: Double
    public let isCombo: Bool
}

public struct ServiceListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddSheet = false
    @State private var services: [ServiceItem] = [
        ServiceItem(name: "Gói Combo Bảo Dưỡng Cấp 40.000km", category: "Gói Combo", estimatedDuration: "3 giờ", price: 2_800_000, isCombo: true),
        ServiceItem(name: "Gói Combo Chăm Sóc & Vệ Sinh Khoang Máy", category: "Gói Combo", estimatedDuration: "1.5 giờ", price: 1_200_000, isCombo: true),
        ServiceItem(name: "Thay dầu động cơ & lọc dầu", category: "Bảo dưỡng", estimatedDuration: "30 phút", price: 250_000, isCombo: false),
        ServiceItem(name: "Vệ sinh hệ thống phanh 4 bánh", category: "Phanh & Gầm", estimatedDuration: "45 phút", price: 350_000, isCombo: false),
        ServiceItem(name: "Cân chỉnh góc đặt bánh xe (thước lái)", category: "Lốp & Cân mâm", estimatedDuration: "60 phút", price: 600_000, isCombo: false),
        ServiceItem(name: "Nạp gas & bảo dưỡng điều hòa ô tô", category: "Điều hòa", estimatedDuration: "60 phút", price: 850_000, isCombo: false)
    ]
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            AppHeaderView(
                title: "Quản Lý Gói Dịch Vụ",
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
            
            List {
                Section("Gói dịch vụ Combo tiết kiệm") {
                    ForEach(services.filter { $0.isCombo }) { item in
                        serviceRow(item)
                    }
                }
                
                Section("Dịch vụ lẻ") {
                    ForEach(services.filter { !$0.isCombo }) { item in
                        serviceRow(item)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showingAddSheet) {
            AddServiceSheet { newService in
                services.insert(newService, at: 0)
            }
        }
    }
    
    @ViewBuilder
    private func serviceRow(_ item: ServiceItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Text(item.price.formattedVND)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)
            }
            
            HStack {
                Text(item.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Label(item.estimatedDuration, systemImage: "clock")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct AddServiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (ServiceItem) -> Void
    
    private let categories = [
        "Gói Combo",
        "Bảo dưỡng",
        "Phanh & Gầm",
        "Lốp & Cân mâm",
        "Điều hòa",
        "Điện & Chẩn đoán"
    ]
    
    @State private var name = ""
    @State private var selectedCategory = "Bảo dưỡng"
    @State private var estimatedDuration = "45 phút"
    @State private var priceText = ""
    @State private var isCombo = false
    
    private var parsedPrice: Double? {
        guard let price = Double(priceText.trimmingCharacters(in: .whitespacesAndNewlines)),
              price > 0 else {
            return nil
        }
        return price
    }
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !estimatedDuration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        parsedPrice != nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin dịch vụ") {
                    TextField("Tên gói dịch vụ", text: $name)
                    Picker("Danh mục", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    Toggle("Là gói Combo tiết kiệm", isOn: $isCombo)
                }
                
                Section("Thời gian & Chi phí") {
                    TextField("Thời gian dự kiến (VD: 45 phút)", text: $estimatedDuration)
                    TextField("Giá dịch vụ (VNĐ)", text: $priceText)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("Thêm gói dịch vụ")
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
                        let newService = ServiceItem(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            category: selectedCategory,
                            estimatedDuration: estimatedDuration.trimmingCharacters(in: .whitespacesAndNewlines),
                            price: price,
                            isCombo: isCombo
                        )
                        onSave(newService)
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
        ServiceListView()
    }
}
