import SwiftUI

public struct AppointmentListView: View {
    @Environment(AppNavigationState.self) private var navigationState: AppNavigationState?
    @State private var viewModel = AppointmentViewModel()
    @State private var showingAddSheet = false
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header chuẩn dùng chung
                AppHeaderView(
                    title: "Quản Lý Lịch Hẹn",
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

                // Thanh lọc danh mục theo trạng thái (cuộn ngang)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(
                            title: "Tất cả",
                            isSelected: viewModel.selectedStatus == nil
                        ) {
                            viewModel.selectedStatus = nil
                        }
                        
                        ForEach(AppointmentStatus.allCases, id: \.self) { status in
                            FilterChip(
                                title: status.title,
                                isSelected: viewModel.selectedStatus == status
                            ) {
                                viewModel.selectedStatus = status
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color(.secondarySystemGroupedBackground))
                
                // Danh sách lịch hẹn xe
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.filteredAppointments) { appointment in
                            AppointmentCardView(appointment: appointment)
                        }
                    }
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .toolbar(.hidden, for: .navigationBar)
            .refreshable {
                await viewModel.fetchAppointments()
            }
            .sheet(isPresented: $showingAddSheet) {
                AddAppointmentSheet { newAppointment in
                    viewModel.addAppointment(newAppointment)
                }
            }
        }
    }
}

private struct AddAppointmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var customerName = ""
    @State private var phoneNumber = ""
    @State private var licensePlate = ""
    @State private var vehicleModel = ""
    @State private var serviceDescription = ""
    @State private var appointmentDate = Date()
    @State private var notes = ""
    
    let onSave: (Appointment) -> Void
    
    private var isValid: Bool {
        !customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !licensePlate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !serviceDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin khách hàng") {
                    TextField("Tên khách hàng", text: $customerName)
                    TextField("Số điện thoại", text: $phoneNumber)
                        .keyboardType(.phonePad)
                }
                
                Section("Thông tin xe & Dịch vụ") {
                    TextField("Biển số xe (VD: 30H-123.45)", text: $licensePlate)
                        .textInputAutocapitalization(.characters)
                    TextField("Dòng xe (VD: Mazda CX-5)", text: $vehicleModel)
                    TextField("Nội dung dịch vụ", text: $serviceDescription, axis: .vertical)
                        .lineLimit(2...4)
                    DatePicker("Thời gian hẹn", selection: $appointmentDate, in: Date()...)
                }
                
                Section("Ghi chú") {
                    TextField("Ghi chú thêm (không bắt buộc)", text: $notes, axis: .vertical)
                        .lineLimit(2...3)
                }
            }
            .navigationTitle("Thêm lịch hẹn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        let appointment = Appointment(
                            customerName: customerName.trimmingCharacters(in: .whitespacesAndNewlines),
                            phoneNumber: phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines),
                            licensePlate: licensePlate.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                            vehicleModel: vehicleModel.trimmingCharacters(in: .whitespacesAndNewlines),
                            serviceDescription: serviceDescription.trimmingCharacters(in: .whitespacesAndNewlines),
                            appointmentDate: appointmentDate,
                            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
                        )
                        onSave(appointment)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.systemGray6))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AppointmentListView()
        .environment(AppNavigationState())
}
