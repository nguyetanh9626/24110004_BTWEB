package vn.hcmute.management.config;

import org.sitemesh.builder.SiteMeshFilterBuilder;
import org.sitemesh.config.ConfigurableSiteMeshFilter;

/**
 * Cấu hình SiteMesh 3 (theo tài liệu): gán decorator theo đường dẫn và loại trừ các trang không cần layout.
 * SiteMesh 3.3 tự thêm tiền tố thư mục decorator (mặc định /WEB-INF/decorators/) vào tên decorator,
 * nên ở đây đặt tiền tố về /WEB-INF/views/decorators/ và dùng tên ngắn web.jsp / admin.jsp như tài liệu.
 */
public class CustomSiteMeshFilter extends ConfigurableSiteMeshFilter {

    @Override
    protected void applyCustomConfiguration(SiteMeshFilterBuilder builder) {
        builder.setDecoratorPrefix("/WEB-INF/views/decorators/");

        // Assigning default decorator if no path specific decorator found
        builder.addDecoratorPath("/*", "web.jsp")
                // Map decorators to specific path patterns.
                .addDecoratorPath("/admin", "admin.jsp")
                .addDecoratorPath("/admin/*", "admin.jsp")
                // Exclude few paths from decoration.
                .addExcludedPath("/login*").addExcludedPath("/login/*")
                .addExcludedPath("/register*").addExcludedPath("/register/*")
                .addExcludedPath("/static/*")
                .addExcludedPath("/uploads/*")
                .addExcludedPath("/api/*");
    }
}
