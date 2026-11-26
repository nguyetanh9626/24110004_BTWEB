package vn.hcmute.management.config;

// Spring Boot 4: TomcatServletWebServerFactory chuyển từ
// org.springframework.boot.web.embedded.tomcat sang org.springframework.boot.tomcat.servlet
import org.springframework.boot.tomcat.servlet.TomcatServletWebServerFactory;
import org.springframework.boot.web.server.WebServerFactory;
import org.springframework.boot.web.server.WebServerFactoryCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Nạp bean cấu hình JSP cho Tomcat nhúng (theo tài liệu).
 */
@Configuration
public class TomcatJSPConfiguration {

    @Bean
    public WebServerFactoryCustomizer<WebServerFactory> staticResourceCustomizer() {
        return factory -> {
            if (factory instanceof TomcatServletWebServerFactory tomcatFactory) {
                tomcatFactory.addContextCustomizers(
                        context -> context.addLifecycleListener(new JSPStaticResourceConfigurer(context)));
            }
        };
    }
}
