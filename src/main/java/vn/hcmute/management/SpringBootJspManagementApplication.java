package vn.hcmute.management;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.servlet.filter.OrderedCharacterEncodingFilter;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.web.filter.CharacterEncodingFilter;

import vn.hcmute.management.config.CustomSiteMeshFilter;
import vn.hcmute.management.config.DatabaseConfigCheck;

@SpringBootApplication
@Configuration
public class SpringBootJspManagementApplication {

    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(SpringBootJspManagementApplication.class);
        app.addListeners(new DatabaseConfigCheck());
        app.run(args);
    }

    /**
     * Định nghĩa filter SiteMesh trong Spring (theo tài liệu).
     */
    @Bean
    FilterRegistrationBean<CustomSiteMeshFilter> siteMeshFilter() {
        FilterRegistrationBean<CustomSiteMeshFilter> filterRegistrationBean = new FilterRegistrationBean<>();
        filterRegistrationBean.setFilter(new CustomSiteMeshFilter()); // adding sitemesh filter
        filterRegistrationBean.addUrlPatterns("/*");
        return filterRegistrationBean;
    }

    /**
     * Hiển thị unicode (tiếng Việt) trên Spring Boot 4 (theo tài liệu).
     * Dùng OrderedCharacterEncodingFilter (lớp con của CharacterEncodingFilter, cài sẵn Ordered.HIGHEST_PRECEDENCE)
     * vì @Order trên phương thức @Bean không được Boot dùng để sắp thứ tự filter: nếu filter chạy sau
     * Spring Security, dữ liệu form tiếng Việt bị đọc sai bằng ISO-8859-1.
     */
    @Bean
    @Order(Ordered.HIGHEST_PRECEDENCE)
    CharacterEncodingFilter characterEncodingFilter() {
        CharacterEncodingFilter filter = new OrderedCharacterEncodingFilter();
        filter.setEncoding("UTF-8");
        filter.setForceEncoding(true);
        return filter;
    }
}
