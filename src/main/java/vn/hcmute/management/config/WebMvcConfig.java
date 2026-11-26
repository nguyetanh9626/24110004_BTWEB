package vn.hcmute.management.config;

import java.nio.file.Paths;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.web.servlet.view.InternalResourceViewResolver;
import org.springframework.web.servlet.view.JstlView;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/** Phục vụ ảnh Category đã upload tại /uploads/** (file nằm ngoài classpath). */
@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    @Value("${app.upload-dir:uploads}")
    private String uploadDir;

    /**
     * ViewResolver cho JSP, vẫn dùng spring.mvc.view.prefix / suffix trong application.properties.
     * Spring Boot 4 chạy Tomcat 11: RequestDispatcher.forward() luôn "finish" response gốc (bỏ qua các wrapper),
     * khiến SiteMesh không còn ghi được trang đã trang trí (trang trắng, Content-Length: 0).
     * Vì vậy render JSP bằng include (alwaysInclude = true) để SiteMesh bọc layout được.
     */
    @Bean
    InternalResourceViewResolver jspViewResolver(
            @Value("${spring.mvc.view.prefix}") String prefix,
            @Value("${spring.mvc.view.suffix}") String suffix) {
        InternalResourceViewResolver resolver = new InternalResourceViewResolver(prefix, suffix);
        resolver.setViewClass(JstlView.class);
        resolver.setAlwaysInclude(true);
        // Khi include, Spring tự đặt Content-Type theo view (mặc định ISO-8859-1) -> đặt UTF-8 cho tiếng Việt
        resolver.setContentType("text/html;charset=UTF-8");
        resolver.setOrder(Ordered.LOWEST_PRECEDENCE - 10);
        return resolver;
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        String location = Paths.get(uploadDir).toAbsolutePath().normalize().toUri().toString();
        if (!location.endsWith("/")) {
            location += "/";
        }
        registry.addResourceHandler("/uploads/**").addResourceLocations(location);
    }
}
