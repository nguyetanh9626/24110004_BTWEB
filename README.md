# SpringBoot_JSP_Management

Bài tập Lập trình Web: **Spring Boot 4 + JSP/JSTL + SiteMesh 3** với đăng ký / đăng nhập / đăng xuất, phân quyền **ADMIN / USER**, CRUD **Category** và **User**, tìm kiếm + phân trang bằng Spring Data JPA (`Page`, `Pageable`, `PageRequest`, `Sort`).

## 1. Công nghệ

| Thành phần | Phiên bản |
|---|---|
| Java | 21 |
| Spring Boot | 4.2.0 (Spring MVC, Spring Data JPA, Spring Security 7, Validation) |
| Tomcat nhúng / Jasper | 11.0.x |
| JSP + JSTL | Jakarta JSTL 3 (`jakarta.tags.core`), Spring form tags, Spring Security taglib |
| SiteMesh | 3.3.0 (`org.sitemesh:sitemesh`) |
| Giao diện | Bootstrap 5.3, Bootstrap Icons (CDN) |
| CSDL | SQL Server 2022 Express (driver `mssql-jdbc`) |
| Build | Maven 3.9 |

## 2. Cấu trúc project

```
SpringBoot_JSP_Management
├── pom.xml
├── application-local.properties.example   # mẫu file chứa user/password DB (bản thật bị .gitignore)
├── scripts/e2e_test.py                    # kiểm thử tự động toàn bộ chức năng qua HTTP
├── src/main/java/vn/hcmute/management
│   ├── SpringBootJspManagementApplication.java   # @Configuration, bean SiteMesh filter + CharacterEncodingFilter
│   ├── config/      JSPStaticResourceConfigurer, TomcatJSPConfiguration, CustomSiteMeshFilter,
│   │                SecurityConfig, WebMvcConfig, DataInitializer
│   ├── controller/  HomeController, AuthController, AdminController, CategoryController,
│   │                UserController, AppErrorController, GlobalModelAdvice, PageSizes
│   ├── dto/         RegisterForm, UserForm, CategoryForm, ProfileForm
│   ├── entity/      Category, User, Role
│   ├── exception/   BusinessException
│   ├── repository/  CategoryRepository, UserRepository, RoleRepository
│   ├── security/    CustomUserDetailsService, RoleBasedSuccessHandler, LoginFailureHandler
│   └── service/     CategoryService, UserService, FileStorageService (+ impl/)
├── src/main/resources
│   ├── application.properties
│   ├── database/    schema.sql, data.sql, create_login.sql
│   └── static/      css/app.css, js/app.js, images/categories/*.svg
└── src/main/webapp/WEB-INF/views
    ├── decorators/  web.jsp (layout người dùng), admin.jsp (layout quản trị)
    ├── common/      taglib.jsp, alert.jsp, confirm-modal.jsp
    ├── auth/        login.jsp, register.jsp        (không áp dụng SiteMesh)
    ├── web/         home.jsp, user-home.jsp, categories.jsp, profile.jsp
    ├── admin/       dashboard.jsp, category/{list,add,edit,_form}.jsp, user/{list,add,edit,_form}.jsp
    └── error/       error.jsp
```

## 3. Cài đặt cơ sở dữ liệu (SQL Server)

Yêu cầu: SQL Server bật **TCP/IP cổng 1433** và chế độ **SQL Server and Windows Authentication**.

```bash
cd src/main/resources/database
# 1) Tạo database SpringBootJspManagement + bảng roles, users, categories (khóa chính, khóa ngoại, unique)
sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i schema.sql
# 2) Dữ liệu mẫu: 2 role, 10 tài khoản (mật khẩu BCrypt), 12 category
sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i data.sql
# 3) Tạo SQL login riêng cho ứng dụng (mật khẩu truyền qua biến, không ghi vào file)
sqlcmd -S localhost\SQLEXPRESS -E -v APP_PASSWORD="MatKhauCuaBan@123" -i create_login.sql
```

> Chạy `sqlcmd` từ **bên trong** thư mục `database` (dùng đường dẫn tương đối), vì `sqlcmd` coi `/` là ký tự bắt đầu tùy chọn.

| File | Tác dụng | Chạy lại nhiều lần |
|---|---|---|
| `schema.sql` | Tạo database và các bảng **nếu chưa có** | An toàn, không xóa bảng hay dữ liệu |
| `data.sql` | Thêm dữ liệu mẫu **nếu chưa có** (theo name / username / email) | An toàn, không tạo trùng |
| `create_login.sql` | Tạo / đổi mật khẩu SQL login `jsp_app` | An toàn |
| `reset.sql` | **XÓA TOÀN BỘ** bảng và dữ liệu để làm lại từ đầu | ⚠ Thao tác xóa dữ liệu, chỉ dùng khi kiểm thử |

Ứng dụng **không tự chạy** các file SQL này và không xóa dữ liệu khi khởi động lại.

Sau đó tạo file **`application-local.properties`** ở thư mục gốc project (cạnh `pom.xml`) từ file mẫu:

```properties
spring.datasource.username=jsp_app
spring.datasource.password=MatKhauCuaBan@123
```

File này đã nằm trong `.gitignore`. Có thể dùng biến môi trường `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` thay thế.
`application.properties` **không** chứa username/password. Nếu thiếu, ứng dụng dừng ngay khi khởi động và in hướng dẫn cấu hình.
Chuỗi kết nối mặc định (trong `application.properties`):

```
jdbc:sqlserver://localhost:1433;databaseName=SpringBootJspManagement;encrypt=true;trustServerCertificate=true
```

> Hibernate chạy ở chế độ `ddl-auto=validate`: bảng được tạo bằng `schema.sql`, Hibernate chỉ kiểm tra khớp với Entity.
> Khi khởi động, `DataInitializer` bảo đảm luôn có 2 role và ít nhất một ADMIN.

## 4. Chạy project

```bash
mvn spring-boot:run
# hoặc đóng gói và chạy file jar (JSP vẫn hoạt động nhờ JSPStaticResourceConfigurer)
mvn clean package
java -jar target/SpringBoot_JSP_Management-1.0.0.jar
```

- **IntelliJ IDEA**: File → Open → chọn `pom.xml` → chạy `SpringBootJspManagementApplication`. Working directory phải là thư mục project (để đọc `application-local.properties`).
- **Eclipse / STS**: File → Import → Existing Maven Projects → Run As → Spring Boot App.
- **VS Code** (Extension Pack for Java): mở file `SpringBootJspManagementApplication.java` → bấm **Run** phía trên hàm `main`, rồi tự mở trình duyệt vào địa chỉ bên dưới.

Mở: <http://localhost:8090>

### Tài khoản mẫu

| Username | Mật khẩu | Quyền | Ghi chú |
|---|---|---|---|
| `admin` | `Admin@123` | ADMIN | |
| `manager` | `Admin@123` | ADMIN | |
| `user1`, `user2`, `chau.pm`, `dung.hd`, `en.vt`, `giang.bt`, `hai.nt` | `User@123` | USER | |
| `phong.dq` | `User@123` | USER | đang bị khóa (kiểm tra thông báo) |

Có thể đăng nhập bằng **username hoặc email**.

## 5. Chức năng và đường dẫn

| URL | Quyền | Mô tả |
|---|---|---|
| `/` | Công khai | Trang chủ (`web/home`) |
| `/register` | Công khai | Đăng ký (role mặc định USER, không thể tự chọn ADMIN) |
| `/login` | Công khai | Đăng nhập; ADMIN → `/admin`, USER → `/home` |
| `POST /logout` | Đã đăng nhập | Đăng xuất (hủy session, xóa cookie JSESSIONID) |
| `/home` | USER, ADMIN | Trang chủ người dùng |
| `/categories` | USER, ADMIN | Xem danh mục đang hoạt động (chỉ đọc), tìm kiếm + phân trang |
| `/profile` | USER, ADMIN | Cập nhật họ tên, đổi mật khẩu (không đổi được role) |
| `/admin` | ADMIN | Dashboard |
| `/admin/categories/searchpaginated?name=&page=&size=` | ADMIN | Danh sách + tìm kiếm + phân trang Category |
| `/admin/categories/add`, `/edit/{id}`, `POST /save`, `POST /delete/{id}` | ADMIN | CRUD Category (upload ảnh hoặc nhập URL) |
| `/admin/users/searchpaginated?keyword=&page=&size=` | ADMIN | Tìm User theo username / họ tên / email + phân trang |
| `/admin/users/add`, `/edit/{id}`, `POST /save`, `POST /delete/{id}` | ADMIN | CRUD User |

**Phân quyền 2 lớp:** cấu hình URL trong `SecurityConfig` (`/admin/**` → `hasRole('ADMIN')`) **và** `@PreAuthorize("hasRole('ADMIN')")` trên các controller quản trị. Menu JSP dùng `<sec:authorize>` để chỉ hiện mục được phép.

**Quy tắc an toàn khi quản lý User:** không tự xóa tài khoản đang đăng nhập; không tự hạ quyền / khóa chính mình; không xóa hoặc hạ quyền ADMIN hoạt động cuối cùng; để trống mật khẩu khi sửa thì giữ nguyên mật khẩu cũ; mật khẩu luôn mã hóa BCrypt.

**Xử lý tham số phân trang:** `size` chỉ nhận 3, 5, 10, 15, 20 (giá trị khác dùng mặc định); `page` nhỏ hơn 1 quy về 1, lớn hơn tổng số trang quy về trang cuối. `page`/`size` không phải số (vd `page=abc`) sẽ được chuyển hướng về danh sách, bỏ tham số sai và giữ từ khóa (`PagingParamAdvice`). Không có dữ liệu hoặc tìm không có kết quả thì hiển thị thông báo, không lỗi.

**Phân trang (theo tài liệu):** `Page<Category> findByNameContaining(String keyword, Pageable page)` → Service → Controller dùng `PageRequest.of(currentPage - 1, pageSize, Sort.by("name"))`, tính `pageNumbers`, truyền sang JSP bằng `ModelMap`. Phân trang thực hiện tại database (OFFSET/FETCH). Link trang, nút Previous/Next, ô chọn page size (3, 5, 10, 15, 20) và nút Xóa đều giữ nguyên từ khóa tìm kiếm.

## 6. Điều chỉnh để tương thích Spring Boot 4 (so với tài liệu)

| Vấn đề | Cách xử lý |
|---|---|
| `TomcatServletWebServerFactory` đổi package | Import `org.springframework.boot.tomcat.servlet.TomcatServletWebServerFactory` |
| `spring-boot-starter-sitemesh:3.3.x` mặc định bọc ViewResolver ("view-resolver mode") | Dùng thư viện lõi `org.sitemesh:sitemesh:3.3.0` và tự đăng ký `CustomSiteMeshFilter` bằng `FilterRegistrationBean` như tài liệu |
| SiteMesh 3.3 tự thêm tiền tố `/WEB-INF/decorators/` vào tên decorator | `builder.setDecoratorPrefix("/WEB-INF/views/decorators/")`, giữ tên `web.jsp` / `admin.jsp` như tài liệu |
| Tomcat 11: `forward()` luôn kết thúc response gốc → trang có decorator bị trắng (Content-Length: 0) | `WebMvcConfig` khai báo `InternalResourceViewResolver` với `alwaysInclude=true` và `contentType=text/html;charset=UTF-8` (vẫn đọc prefix/suffix từ `application.properties`) |
| `@Order` trên `@Bean` không sắp thứ tự filter → form tiếng Việt bị lỗi font | Bean `characterEncodingFilter()` trả về `OrderedCharacterEncodingFilter` (luôn chạy trước Spring Security) |
| Spring Security bật CSRF | Đăng xuất và xóa dùng `POST` kèm CSRF token; xác nhận xóa bằng hộp thoại Bootstrap |

## 7. Kiểm thử

**Kiểm thử đơn vị (không cần database):** `mvn test` chạy 21 test cho `PageSizes`, `PagingParamAdvice`, `DatabaseConfigCheck`.

**Kiểm thử end-to-end:** script `scripts/e2e_test.py` (Python 3, không cần thư viện ngoài) gửi request HTTP thật tới ứng dụng đang chạy và kiểm tra 100 mục:
- JSP, JSTL, SiteMesh (layout web / admin, trang đăng nhập không bị áp layout), UTF-8, CSS/JS/ảnh tải được, mọi trang theo từng vai trò không lỗi 404/500.
- Đăng ký (trùng username/email, validate, mật khẩu lưu BCrypt trong DB), đăng nhập (đúng/sai/bị khóa/bằng email), đăng xuất.
- USER gọi trực tiếp URL thêm/sửa/xóa của ADMIN bị chặn 403 và dữ liệu không đổi.
- CRUD Category (upload ảnh, trùng tên, sửa, xóa, ID không tồn tại/sai kiểu), CRUD User (đổi role, giữ mật khẩu cũ, không tự xóa/hạ quyền).
- Tìm kiếm + phân trang: giữ từ khóa, page size hợp lệ/không hợp lệ, page = 0, âm, quá lớn, không phải số.

```bash
mvn spring-boot:run          # cửa sổ 1
python scripts/e2e_test.py   # cửa sổ 2  ->  100/100 passed
# chạy với cổng khác: set BASE=http://localhost:8092  (PowerShell: $env:BASE="http://localhost:8092")
```

Script tự dọn dẹp tài khoản và category tạo ra trong lúc kiểm thử.
