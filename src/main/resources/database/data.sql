/* =====================================================================
   Dữ liệu mẫu. Chạy SAU schema.sql:
     sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i data.sql
   AN TOÀN KHI CHẠY LẠI: mỗi bản ghi chỉ được thêm nếu chưa tồn tại
   (theo name / username / email), không tạo trùng, không ghi đè dữ liệu đã sửa.
   Mật khẩu đã được mã hóa BCrypt:
     admin, manager           -> Admin@123   (ADMIN)
     các tài khoản còn lại    -> User@123    (USER)
   ===================================================================== */
USE SpringBootJspManagement;
GO
SET NOCOUNT ON;
GO

/* ---------- Roles ---------- */
INSERT INTO dbo.roles (name)
SELECT v.name FROM (VALUES (N'ADMIN'), (N'USER')) AS v(name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.roles r WHERE r.name = v.name);
GO

/* ---------- Users ---------- */
DECLARE @adminHash NVARCHAR(100) = N'$2a$10$QzuEAqCRgBt6HVKxtdjmCe2Cd7JkIpcXNW84q.oPwQRXTDglDaDiG'; -- Admin@123
DECLARE @userHash  NVARCHAR(100) = N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6'; -- User@123

INSERT INTO dbo.users (full_name, username, email, password, enabled, role_id)
SELECT v.full_name, v.username, v.email,
       CASE v.role_name WHEN N'ADMIN' THEN @adminHash ELSE @userHash END,
       v.enabled, r.id
FROM (VALUES
    (N'Quản trị viên',   N'admin',    N'admin@example.com',    1, N'ADMIN'),
    (N'Trần Quản Lý',    N'manager',  N'manager@example.com',  1, N'ADMIN'),
    (N'Nguyễn Văn An',   N'user1',    N'user1@example.com',    1, N'USER'),
    (N'Lê Thị Bình',     N'user2',    N'user2@example.com',    1, N'USER'),
    (N'Phạm Minh Châu',  N'chau.pm',  N'chau.pm@example.com',  1, N'USER'),
    (N'Hoàng Đức Dũng',  N'dung.hd',  N'dung.hd@example.com',  1, N'USER'),
    (N'Võ Thị Én',       N'en.vt',    N'en.vt@example.com',    1, N'USER'),
    (N'Đặng Quốc Phong', N'phong.dq', N'phong.dq@example.com', 0, N'USER'),
    (N'Bùi Thu Giang',   N'giang.bt', N'giang.bt@example.com', 1, N'USER'),
    (N'Ngô Thanh Hải',   N'hai.nt',   N'hai.nt@example.com',   1, N'USER')
) AS v(full_name, username, email, enabled, role_name)
JOIN dbo.roles r ON r.name = v.role_name
WHERE NOT EXISTS (SELECT 1 FROM dbo.users u WHERE u.username = v.username OR u.email = v.email);
GO

/* ---------- Categories ---------- */
INSERT INTO dbo.categories (name, images, description, status)
SELECT v.name, v.images, v.description, v.status
FROM (VALUES
    (N'Điện thoại',         N'/static/images/categories/dien-thoai.svg', N'Điện thoại thông minh các hãng',      1),
    (N'Laptop',             N'/static/images/categories/laptop.svg',     N'Máy tính xách tay văn phòng, gaming',  1),
    (N'Máy tính bảng',      N'/static/images/categories/tablet.svg',     N'iPad, tablet Android',                 1),
    (N'Đồng hồ thông minh', N'/static/images/categories/dong-ho.svg',    N'Smartwatch, vòng đeo sức khỏe',        1),
    (N'Tai nghe',           N'/static/images/categories/tai-nghe.svg',   N'Tai nghe có dây, không dây, chống ồn', 1),
    (N'Loa Bluetooth',      N'/static/images/categories/loa.svg',        N'Loa di động, loa thông minh',          1),
    (N'Bàn phím',           N'/static/images/categories/ban-phim.svg',   N'Bàn phím cơ, bàn phím văn phòng',      1),
    (N'Chuột máy tính',     N'/static/images/categories/chuot.svg',      N'Chuột gaming, chuột không dây',        1),
    (N'Màn hình',           N'/static/images/categories/man-hinh.svg',   N'Màn hình máy tính các kích thước',     1),
    (N'Máy ảnh',            N'/static/images/categories/may-anh.svg',    N'Máy ảnh kỹ thuật số, mirrorless',      0),
    (N'Phụ kiện',           N'/static/images/categories/phu-kien.svg',   N'Sạc, cáp, ốp lưng, giá đỡ',            1),
    (N'Thiết bị mạng',      N'/static/images/categories/mang.svg',       N'Router, bộ phát Wi-Fi, switch',        1)
) AS v(name, images, description, status)
WHERE NOT EXISTS (SELECT 1 FROM dbo.categories c WHERE c.name = v.name);
GO
