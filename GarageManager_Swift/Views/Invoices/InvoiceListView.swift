import SwiftUI

public struct InvoiceListView: View {
    @Environment(AppNavigationState.self) private var navigationState: AppNavigationState?
    @State private var viewModel = InvoiceViewModel()
    @State private var showingAddSheet = false
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                AppHeaderView(
                    title: "Quản Lý Hoá Đơn",
                    backTitle: "Trang chủ",
                    backAction: {
                        navigationState?.navigateToHome()
                    },
                    trailingIcon: "plus.circle.fill",
                    trailingAction: {
                        showingAddSheet = true
                    }
                )
                
                Divider()
                
                List {
                    ForEach(viewModel.filteredWorkOrders) { order in
                        NavigationLink {
                            InvoiceDetailView(order: order)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(order.code)
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                    
                                    Spacer()
                                    
                                    StatusBadge(order.status.title, color: order.status.color)
                                }
                                
                                HStack {
                                    Text(order.licensePlate)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color(.systemGray5))
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                    
                                    Text(order.vehicleModel)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    
                                    Spacer()
                                    
                                    Text(order.totalAmount.formattedVND)
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.blue)
                                }
                                
                                HStack {
                                    Text(order.customerName)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                    
                                    Spacer()
                                    
                                    if let tech = order.technicianName {
                                        Text("Thợ: \(tech)")
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .refreshable {
                await viewModel.fetchWorkOrders()
            }
            .sheet(isPresented: $showingAddSheet) {
                AddInvoiceSheet(orderCode: viewModel.nextOrderCode()) { newOrder in
                    viewModel.addWorkOrder(newOrder)
                }
            }
        }
    }
}

private struct AddInvoiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let orderCode: String
    let onSave: (WorkOrder) -> Void
    
    @State private var customerName = ""
    @State private var phoneNumber = ""
    @State private var licensePlate = ""
    @State private var vehicleModel = ""
    @State private var technicianName = ""
    @State private var laborCostText = ""
    @State private var partsCostText = ""
    @State private var discountText = ""
    @State private var notes = ""
    
    private var laborCost: Double { Double(laborCostText) ?? 0 }
    private var partsCost: Double { Double(partsCostText) ?? 0 }
    private var discount: Double { Double(discountText) ?? 0 }
    private var estimatedTotal: Double { max(0, laborCost + partsCost - discount) }
    
    private var isValid: Bool {
        !customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !licensePlate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin khách hàng & Xe") {
                    TextField("Tên khách hàng", text: $customerName)
                    TextField("Số điện thoại", text: $phoneNumber)
                        .keyboardType(.phonePad)
                    TextField("Biển số xe (VD: 30H-123.45)", text: $licensePlate)
                        .textInputAutocapitalization(.characters)
                    TextField("Dòng xe (VD: Toyota Camry)", text: $vehicleModel)
                    TextField("Kỹ thuật viên phụ trách", text: $technicianName)
                }
                
                Section("Chi phí dự kiến (VNĐ)") {
                    TextField("Tiền công thợ", text: $laborCostText)
                        .keyboardType(.numberPad)
                    TextField("Tiền phụ tùng", text: $partsCostText)
                        .keyboardType(.numberPad)
                    TextField("Giảm giá", text: $discountText)
                        .keyboardType(.numberPad)
                    
                    HStack {
                        Text("Tổng cộng")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(estimatedTotal.formattedVND)
                            .fontWeight(.bold)
                            .foregroundStyle(.blue)
                    }
                }
                
                Section("Ghi chú công việc") {
                    TextField("Mô tả hạng mục sửa chữa", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Tạo hoá đơn \(orderCode)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        let trimmedTech = technicianName.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        let newOrder = WorkOrder(
                            code: orderCode,
                            customerName: customerName.trimmingCharacters(in: .whitespacesAndNewlines),
                            phoneNumber: phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines),
                            licensePlate: licensePlate.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                            vehicleModel: vehicleModel.trimmingCharacters(in: .whitespacesAndNewlines),
                            technicianName: trimmedTech.isEmpty ? nil : trimmedTech,
                            laborCost: laborCost,
                            partsCost: partsCost,
                            discount: discount,
                            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
                        )
                        onSave(newOrder)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    InvoiceListView()
        .environment(AppNavigationState())
}
