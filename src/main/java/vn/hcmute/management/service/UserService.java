package vn.hcmute.management.service;

import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import vn.hcmute.management.dto.ProfileForm;
import vn.hcmute.management.dto.RegisterForm;
import vn.hcmute.management.dto.UserForm;
import vn.hcmute.management.entity.Role;
import vn.hcmute.management.entity.User;

public interface UserService {

    Page<User> findAll(Pageable pageable);

    /** Tìm theo username, họ tên hoặc email + phân trang. */
    Page<User> search(String keyword, Pageable pageable);

    long count();

    long countByRole(String roleName);

    Optional<User> findById(Long id);

    Optional<User> findByUsername(String username);

    List<Role> findAllRoles();

    boolean existsByUsername(String username, Long excludeId);

    boolean existsByEmail(String email, Long excludeId);

    /** Đăng ký: role luôn là USER, mật khẩu mã hóa BCrypt. */
    User register(RegisterForm form);

    User createByAdmin(UserForm form);

    User updateByAdmin(UserForm form, String currentUsername);

    void deleteByAdmin(Long id, String currentUsername);

    User updateProfile(String username, ProfileForm form);
}
