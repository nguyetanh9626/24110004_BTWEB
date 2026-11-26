package vn.hcmute.management.service.impl;

import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import vn.hcmute.management.dto.ProfileForm;
import vn.hcmute.management.dto.RegisterForm;
import vn.hcmute.management.dto.UserForm;
import vn.hcmute.management.entity.Role;
import vn.hcmute.management.entity.User;
import vn.hcmute.management.exception.BusinessException;
import vn.hcmute.management.repository.RoleRepository;
import vn.hcmute.management.repository.UserRepository;
import vn.hcmute.management.service.UserService;

@Service
public class UserServiceImpl implements UserService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;

    public UserServiceImpl(UserRepository userRepository, RoleRepository roleRepository,
            PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public Page<User> findAll(Pageable pageable) {
        return userRepository.findAll(pageable);
    }

    @Override
    public Page<User> search(String keyword, Pageable pageable) {
        return userRepository.search(keyword, pageable);
    }

    @Override
    public long count() {
        return userRepository.count();
    }

    @Override
    public long countByRole(String roleName) {
        return userRepository.countByRole_Name(roleName);
    }

    @Override
    public Optional<User> findById(Long id) {
        return userRepository.findById(id);
    }

    @Override
    public Optional<User> findByUsername(String username) {
        return userRepository.findByUsernameIgnoreCase(username);
    }

    @Override
    public List<Role> findAllRoles() {
        return roleRepository.findAll(Sort.by("name"));
    }

    @Override
    public boolean existsByUsername(String username, Long excludeId) {
        String u = username == null ? "" : username.trim();
        return excludeId == null ? userRepository.existsByUsernameIgnoreCase(u)
                : userRepository.existsByUsernameIgnoreCaseAndIdNot(u, excludeId);
    }

    @Override
    public boolean existsByEmail(String email, Long excludeId) {
        String e = email == null ? "" : email.trim();
        return excludeId == null ? userRepository.existsByEmailIgnoreCase(e)
                : userRepository.existsByEmailIgnoreCaseAndIdNot(e, excludeId);
    }

    @Override
    @Transactional
    public User register(RegisterForm form) {
        if (existsByUsername(form.getUsername(), null)) {
            throw new BusinessException("Tên đăng nhập đã tồn tại");
        }
        if (existsByEmail(form.getEmail(), null)) {
            throw new BusinessException("Email đã được sử dụng");
        }
        User user = new User();
        user.setFullName(form.getFullName().trim());
        user.setUsername(form.getUsername().trim());
        user.setEmail(form.getEmail().trim().toLowerCase());
        user.setPassword(passwordEncoder.encode(form.getPassword()));
        user.setEnabled(Boolean.TRUE);
        user.setRole(getRole(Role.USER)); // luôn là USER, không nhận role từ request
        return userRepository.save(user);
    }

    @Override
    @Transactional
    public User createByAdmin(UserForm form) {
        if (existsByUsername(form.getUsername(), null)) {
            throw new BusinessException("Tên đăng nhập đã tồn tại");
        }
        if (existsByEmail(form.getEmail(), null)) {
            throw new BusinessException("Email đã được sử dụng");
        }
        if (!StringUtils.hasText(form.getPassword())) {
            throw new BusinessException("Vui lòng nhập mật khẩu");
        }
        User user = new User();
        applyCommon(user, form);
        user.setPassword(passwordEncoder.encode(form.getPassword()));
        return userRepository.save(user);
    }

    @Override
    @Transactional
    public User updateByAdmin(UserForm form, String currentUsername) {
        User user = userRepository.findById(form.getId())
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản có ID = " + form.getId()));
        if (existsByUsername(form.getUsername(), user.getId())) {
            throw new BusinessException("Tên đăng nhập đã tồn tại");
        }
        if (existsByEmail(form.getEmail(), user.getId())) {
            throw new BusinessException("Email đã được sử dụng");
        }

        boolean wasActiveAdmin = user.isAdmin() && Boolean.TRUE.equals(user.getEnabled());
        boolean willBeActiveAdmin = Role.ADMIN.equals(form.getRoleName()) && Boolean.TRUE.equals(form.getEnabled());
        boolean isSelf = user.getUsername().equalsIgnoreCase(currentUsername);

        if (wasActiveAdmin && !willBeActiveAdmin) {
            if (isSelf) {
                throw new BusinessException("Bạn không thể tự hạ quyền hoặc khóa chính tài khoản đang đăng nhập");
            }
            if (userRepository.countByRole_NameAndEnabledTrue(Role.ADMIN) <= 1) {
                throw new BusinessException(
                        "Không thể thay đổi: hệ thống phải còn ít nhất một tài khoản ADMIN hoạt động");
            }
        }
        if (isSelf && !user.getUsername().equals(form.getUsername().trim())) {
            throw new BusinessException("Không thể đổi tên đăng nhập của tài khoản đang đăng nhập");
        }

        applyCommon(user, form);
        // Không nhập mật khẩu mới thì giữ nguyên mật khẩu cũ (đã mã hóa)
        if (StringUtils.hasText(form.getPassword())) {
            user.setPassword(passwordEncoder.encode(form.getPassword()));
        }
        return userRepository.save(user);
    }

    @Override
    @Transactional
    public void deleteByAdmin(Long id, String currentUsername) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản có ID = " + id));
        if (user.getUsername().equalsIgnoreCase(currentUsername)) {
            throw new BusinessException("Bạn không thể tự xóa tài khoản đang đăng nhập");
        }
        if (user.isAdmin() && Boolean.TRUE.equals(user.getEnabled())
                && userRepository.countByRole_NameAndEnabledTrue(Role.ADMIN) <= 1) {
            throw new BusinessException("Không thể xóa: hệ thống phải còn ít nhất một tài khoản ADMIN hoạt động");
        }
        userRepository.delete(user);
    }

    @Override
    @Transactional
    public User updateProfile(String username, ProfileForm form) {
        User user = userRepository.findByUsernameIgnoreCase(username)
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản"));
        user.setFullName(form.getFullName().trim());
        if (StringUtils.hasText(form.getNewPassword())) {
            if (!StringUtils.hasText(form.getCurrentPassword())
                    || !passwordEncoder.matches(form.getCurrentPassword(), user.getPassword())) {
                throw new BusinessException("Mật khẩu hiện tại không đúng");
            }
            user.setPassword(passwordEncoder.encode(form.getNewPassword()));
        }
        return userRepository.save(user);
    }

    private void applyCommon(User user, UserForm form) {
        user.setFullName(form.getFullName().trim());
        user.setUsername(form.getUsername().trim());
        user.setEmail(form.getEmail().trim().toLowerCase());
        user.setEnabled(form.getEnabled() == null ? Boolean.FALSE : form.getEnabled());
        user.setRole(getRole(form.getRoleName()));
    }

    private Role getRole(String name) {
        return roleRepository.findByName(name)
                .orElseThrow(() -> new BusinessException("Quyền không hợp lệ: " + name));
    }
}
