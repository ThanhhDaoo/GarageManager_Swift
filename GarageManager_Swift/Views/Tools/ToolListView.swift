import SwiftUI

public struct ToolListView: View {
    @Environment(AppNavigationState.self) private var navigationState: AppNavigationState?
    @State private var viewModel = ToolViewModel()
    @State private var reportingTool: Tool?
    @State private var showingAddSheet = false
    public init() {}
    
    private let kpiColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                AppHeaderView(
                    title: "Quản Lý Dụng Cụ",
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
                
                ScrollView {
                    VStack(spacing: 16) {
                        // 4 Thẻ KPI
                        LazyVGrid(columns: kpiColumns, spacing: 10) {
                            MetricCard(
                                title: "Tổng số",
                                value: "\(viewModel.totalCount)",
                                icon: "archivebox.fill",
                                color: .blue
                            )
                            
                            MetricCard(
                                title: "Sẵn sàng",
                                value: "\(viewModel.availableCount)",
                                icon: "checkmark.circle.fill",
                                color: .green
                            )
                            
                            MetricCard(
                                title: "Báo hỏng",
                                value: "\(viewModel.brokenCount)",
                                icon: "exclamationmark.triangle.fill",
                                color: .red
                            )
                            
                            MetricCard(
                                title: "Đang dùng",
                                value: "\(viewModel.inUseCount)",
                                icon: "wrench.adjustable.fill",
                                color: .orange
                            )
                        }
                        
                        // Danh sách đồ nghề
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Trang thiết bị & Dụng cụ")
                                .font(.headline)
                            
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.tools) { tool in
                                    ToolCardView(tool: tool) {
                                        reportingTool = tool
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
                .background(Color(.systemGroupedBackground))
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $reportingTool) { tool in
                DamageReportSheet(tool: tool) { count, reason in
                    Task {
                        await viewModel.reportDamage(for: tool, brokenCount: count, reason: reason)
                    }
                }
            }
            .refreshable {
                await viewModel.fetchTools()
            }
            .sheet(isPresented: $showingAddSheet) {
                AddToolSheet(toolCode: viewModel.nextToolCode()) { newTool in
                    viewModel.addTool(newTool)
                }
            }
        }
    }
}

private struct AddToolSheet: View {
    @Environment(\.dismiss) private var dismiss
    let toolCode: String
    let onSave: (Tool) -> Void
    
    private let categories = [
        "Dụng cụ khí nén",
        "Dụng cụ cầm tay",
        "Thiết bị điện tử",
        "Dụng cụ đo kiểm",
        "Thiết bị nâng hạ"
    ]
    
    @State private var name = ""
    @State private var selectedCategory = "Dụng cụ cầm tay"
    @State private var quantity = 1
    @State private var unitPriceText = ""
    @State private var location = ""
    @State private var notes = ""
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin dụng cụ") {
                    TextField("Tên dụng cụ / thiết bị", text: $name)
                    Picker("Danh mục", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    Stepper("Số lượng: \(quantity)", value: $quantity, in: 1...100)
                }
                
                Section("Chi tiết lưu trữ & Giá trị") {
                    TextField("Đơn giá ước tính (VNĐ)", text: $unitPriceText)
                        .keyboardType(.numberPad)
                    TextField("Vị trí cất giữ (VD: Tủ A1)", text: $location)
                    TextField("Ghi chú (không bắt buộc)", text: $notes, axis: .vertical)
                        .lineLimit(2...3)
                }
            }
            .navigationTitle("Thêm dụng cụ \(toolCode)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        let trimmedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        let newTool = Tool(
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            code: toolCode,
                            category: selectedCategory,
                            totalQuantity: quantity,
                            availableQuantity: quantity,
                            unitPrice: Double(unitPriceText),
                            location: trimmedLocation.isEmpty ? nil : trimmedLocation,
                            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
                        )
                        onSave(newTool)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

#Preview {
    ToolListView()
        .environment(AppNavigationState())
}
