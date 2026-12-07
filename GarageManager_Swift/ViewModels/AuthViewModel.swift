import Foundation
import Observation
import Supabase

@Observable
public final class AuthViewModel {
    private static let rememberedEmailKey = "auth_remembered_email"
    private static let rememberMeKey = "auth_remember_me"

    public var email: String
    public var password: String = ""
    public var isLoading: Bool = false
    public var errorMessage: String?
    public var isPasswordVisible: Bool = false
    public var rememberMe: Bool
    
    public init() {
        let shouldRemember = UserDefaults.standard.object(forKey: Self.rememberMeKey) as? Bool ?? true
        self.rememberMe = shouldRemember
        self.email = shouldRemember ? (UserDefaults.standard.string(forKey: Self.rememberedEmailKey) ?? "") : ""
    }
    
    /// Kiểm tra tính hợp lệ sơ bộ của form
    public var isFormValid: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        password.count >= 6
    }
    
    /// Xử lý đăng nhập qua Supabase Auth (có fallback cho tài khoản demo)
    @MainActor
    public func signIn() async -> Bool {
        guard isFormValid else {
            errorMessage = "Vui lòng nhập email hợp lệ và mật khẩu từ 6 ký tự trở lên."
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // 1. Cho phép tài khoản demo nội bộ đăng nhập nhanh không cần mạng
        if (trimmedEmail == "admin@mtpro.vn" || trimmedEmail == "demo@garage.vn") && password == "123456" {
            try? await Task.sleep(nanoseconds: 600_000_000)
            persistRememberedEmail(trimmedEmail)
            isLoading = false
            return true
        }
        
        // 2. Gọi Supabase Auth API
        do {
            _ = try await SupabaseManager.shared.client.auth.signIn(
                email: trimmedEmail,
                password: password
            )
            persistRememberedEmail(trimmedEmail)
            isLoading = false
            return true
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    private func persistRememberedEmail(_ email: String) {
        UserDefaults.standard.set(rememberMe, forKey: Self.rememberMeKey)
        if rememberMe {
            UserDefaults.standard.set(email, forKey: Self.rememberedEmailKey)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.rememberedEmailKey)
        }
    }
    
    /// Gửi email khôi phục mật khẩu qua Supabase Auth
    @MainActor
    public func sendPasswordReset(to rawEmail: String) async -> String {
        let trimmedEmail = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmedEmail.isEmpty, trimmedEmail.contains("@") else {
            return "Vui lòng nhập địa chỉ email hợp lệ để khôi phục mật khẩu."
        }
        
        do {
            try await SupabaseManager.shared.client.auth.resetPasswordForEmail(trimmedEmail)
            return "Liên kết đặt lại mật khẩu đã được gửi tới \(trimmedEmail)."
        } catch {
            return "Không thể gửi yêu cầu khôi phục: \(error.localizedDescription)"
        }
    }
    
    /// Đăng xuất khỏi hệ thống
    @MainActor
    public func signOut() async {
        try? await SupabaseManager.shared.client.auth.signOut()
    }
}

