package vn.hcmute.management.config;

import org.springframework.boot.context.event.ApplicationEnvironmentPreparedEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.util.StringUtils;

/**
 * Kiểm tra sớm thông tin đăng nhập SQL Server trước khi Spring tạo DataSource.
 * Nếu thiếu, dừng ứng dụng với hướng dẫn rõ ràng thay vì lỗi khó hiểu
 * ("Login failed for user ''", "Unable to determine Dialect").
 */
public class DatabaseConfigCheck implements ApplicationListener<ApplicationEnvironmentPreparedEvent> {

    @Override
    public void onApplicationEvent(ApplicationEnvironmentPreparedEvent event) {
        ConfigurableEnvironment env = event.getEnvironment();
        String user = env.getProperty("spring.datasource.username");
        String password = env.getProperty("spring.datasource.password");
        if (!StringUtils.hasText(user) || !StringUtils.hasText(password)) {
            throw new IllegalStateException("""

                    Chưa cấu hình tài khoản đăng nhập SQL Server.
                    Tạo file application-local.properties ở thư mục gốc project (cạnh pom.xml), nội dung:
                        spring.datasource.username=<tên SQL login>
                        spring.datasource.password=<mật khẩu>
                    (copy từ application-local.properties.example) hoặc đặt biến môi trường DB_USERNAME, DB_PASSWORD.
                    Thư mục đang chạy: %s
                    Xem hướng dẫn tại README.md, mục 3.""".formatted(System.getProperty("user.dir")));
        }
    }
}
