package vn.hcmute.management.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import vn.hcmute.management.entity.Role;
import vn.hcmute.management.entity.User;
import vn.hcmute.management.repository.RoleRepository;
import vn.hcmute.management.repository.UserRepository;

/**
 * Lưới an toàn khi khởi động: bảo đảm có đủ 2 role và luôn có ít nhất một ADMIN.
 * Dữ liệu mẫu đầy đủ nằm trong src/main/resources/database/data.sql.
 */
@Component
public class DataInitializer implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(DataInitializer.class);

    private final RoleRepository roleRepository;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public DataInitializer(RoleRepository roleRepository, UserRepository userRepository,
            PasswordEncoder passwordEncoder) {
        this.roleRepository = roleRepository;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        Role admin = roleRepository.findByName(Role.ADMIN).orElseGet(() -> roleRepository.save(new Role(Role.ADMIN)));
        roleRepository.findByName(Role.USER).orElseGet(() -> roleRepository.save(new Role(Role.USER)));

        if (userRepository.countByRole_Name(Role.ADMIN) == 0) {
            User u = new User();
            u.setFullName("Quản trị viên");
            u.setUsername("admin");
            u.setEmail("admin@example.com");
            u.setPassword(passwordEncoder.encode("Admin@123"));
            u.setEnabled(Boolean.TRUE);
            u.setRole(admin);
            userRepository.save(u);
            log.warn("Chưa có tài khoản ADMIN -> đã tạo admin / Admin@123. Hãy đổi mật khẩu sau khi đăng nhập.");
        }
    }
}
