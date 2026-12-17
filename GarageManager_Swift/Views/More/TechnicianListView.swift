import SwiftUI

public struct TechnicianListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddSheet = false
    @State private var technicians: [Technician] = [
        Technician(fullName: "Nguyễn Văn Tuấn", phone: "0912 345 678", role: "Thợ trưởng", specialty: "Máy - Gầm - Điện động cơ", status: .busy, activeOrdersCount: 2, rating: 4.9),
        Technician(fullName: "Trần Văn Bình", phone: "0923 456 789", role: "Kỹ thuật viên", specialty: "Điện lạnh & Điều hòa", status: .busy, activeOrdersCount: 1, rating: 4.8),
        Technician(fullName: "Lê Hoàng Nam", phone: "0934 567 890", role: "Kỹ thuật viên", specialty: "Bảo dưỡng định kỳ & Lốp", status: .available, activeOrdersCount: 0, rating: 4.7),
        Technician(fullName: "Hoàng Minh Đức", phone: "0945 678 901", role: "Học việc", specialty: "Rửa xe & Vệ sinh khoang máy", status: .offDuty, activeOrdersCount: 0, rating: 4.5)
    ]
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            AppHeaderView(
                title: "Quản Lý Nhân Sự",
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
                ForEach(technicians) { tech in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(tech.fullName)
                                    .font(.headline)
                                Text(tech.role)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            StatusBadge(tech.status.title, color: tech.status.color)
                        }
                        
                        HStack {
                            Label(tech.specialty, systemImage: "wrench.and.screwdriver")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Divider()
                        
                        HStack {
                            Label(tech.phone, systemImage: "phone.fill")
                                .font(.caption2)
                                .foregroundStyle(.blue)
                            
                            Spacer()
                            
                            Label(String(format: "%.1f ★", tech.rating), systemImage: "star.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                            
                            Text("•")
                                .foregroundStyle(.secondary)
                            
                            Text("Đang nhận: \(tech.activeOrdersCount) xe")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showingAddSheet) {
            AddTechnicianSheet { newTechnician in
                technicians.insert(newTechnician, at: 0)
            }
        }
    }
}

private struct AddTechnicianSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (Technician) -> Void
    
    private let roles = [
        "Thợ trưởng",
        "Kỹ thuật viên",
        "Thợ điện ô tô",
        "Thợ đồng sơn",
        "Học việc"
    ]
    
    @State private var fullName = ""
    @State private var phone = ""
    @State private var selectedRole = "Kỹ thuật viên"
    @State private var specialty = ""
    @State private var selectedStatus: TechnicianStatus = .available
    
    private var isValid: Bool {
        !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !specialty.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin nhân sự") {
                    TextField("Họ và tên", text: $fullName)
                    TextField("Số điện thoại", text: $phone)
                        .keyboardType(.phonePad)
                    Picker("Chức vụ", selection: $selectedRole) {
                        ForEach(roles, id: \.self) { role in
                            Text(role).tag(role)
                        }
                    }
                }
                
                Section("Chuyên môn & Trạng thái") {
                    TextField("Chuyên môn (VD: Máy - Gầm)", text: $specialty)
                    Picker("Trạng thái hiện tại", selection: $selectedStatus) {
                        ForEach(TechnicianStatus.allCases, id: \.self) { status in
                            Text(status.title).tag(status)
                        }
                    }
                }
            }
            .navigationTitle("Thêm kỹ thuật viên")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        let newTechnician = Technician(
                            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
                            phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
                            role: selectedRole,
                            specialty: specialty.trimmingCharacters(in: .whitespacesAndNewlines),
                            status: selectedStatus
                        )
                        onSave(newTechnician)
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
        TechnicianListView()
    }
}
