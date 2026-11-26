package vn.hcmute.management.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Form thêm/sửa User trong trang quản trị.
 * Mật khẩu: bắt buộc khi thêm; khi sửa để trống nghĩa là giữ nguyên mật khẩu cũ (kiểm tra ở controller).
 */
public class UserForm {

    private Long id;

    @NotBlank(message = "Vui lòng nhập họ và tên")
    @Size(max = 100, message = "Họ và tên tối đa 100 ký tự")
    private String fullName;

    @NotBlank(message = "Vui lòng nhập tên đăng nhập")
    @Pattern(regexp = "^[a-zA-Z0-9._]{3,50}$",
            message = "Tên đăng nhập 3-50 ký tự, chỉ gồm chữ không dấu, số, dấu chấm hoặc gạch dưới")
    private String username;

    @NotBlank(message = "Vui lòng nhập email")
    @Email(regexp = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$", message = "Email không hợp lệ")
    @Size(max = 100, message = "Email tối đa 100 ký tự")
    private String email;

    @Size(max = 64, message = "Mật khẩu tối đa 64 ký tự")
    private String password;

    private String confirmPassword;

    @NotBlank(message = "Vui lòng chọn quyền")
    private String roleName = "USER";

    private Boolean enabled = Boolean.TRUE;

    public boolean isNew() {
        return id == null;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getConfirmPassword() { return confirmPassword; }
    public void setConfirmPassword(String confirmPassword) { this.confirmPassword = confirmPassword; }
    public String getRoleName() { return roleName; }
    public void setRoleName(String roleName) { this.roleName = roleName; }
    public Boolean getEnabled() { return enabled; }
    public void setEnabled(Boolean enabled) { this.enabled = enabled; }
}
