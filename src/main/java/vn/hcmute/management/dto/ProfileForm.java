package vn.hcmute.management.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** USER tự cập nhật thông tin. Không có trường role/username: người dùng không thể tự nâng quyền. */
public class ProfileForm {

    @NotBlank(message = "Vui lòng nhập họ và tên")
    @Size(max = 100, message = "Họ và tên tối đa 100 ký tự")
    private String fullName;

    private String currentPassword;

    @Size(max = 64, message = "Mật khẩu tối đa 64 ký tự")
    private String newPassword;

    private String confirmPassword;

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getCurrentPassword() { return currentPassword; }
    public void setCurrentPassword(String currentPassword) { this.currentPassword = currentPassword; }
    public String getNewPassword() { return newPassword; }
    public void setNewPassword(String newPassword) { this.newPassword = newPassword; }
    public String getConfirmPassword() { return confirmPassword; }
    public void setConfirmPassword(String confirmPassword) { this.confirmPassword = confirmPassword; }
}
