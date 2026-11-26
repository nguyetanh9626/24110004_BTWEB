/* =====================================================================
   Dữ liệu mẫu. Chạy SAU schema.sql:
     sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i data.sql
   Mật khẩu đã được mã hóa BCrypt:
     admin, manager           -> Admin@123   (ADMIN)
     các tài khoản còn lại    -> User@123    (USER)
   ===================================================================== */
USE SpringBootJspManagement;
GO

SET IDENTITY_INSERT dbo.roles ON;
INSERT INTO dbo.roles (id, name) VALUES (1, N'ADMIN'), (2, N'USER');
SET IDENTITY_INSERT dbo.roles OFF;
GO

INSERT INTO dbo.users (full_name, username, email, password, enabled, role_id) VALUES
(N'Quản trị viên',      N'admin',     N'admin@example.com',     N'$2a$10$QzuEAqCRgBt6HVKxtdjmCe2Cd7JkIpcXNW84q.oPwQRXTDglDaDiG', 1, 1),
(N'Trần Quản Lý',       N'manager',   N'manager@example.com',   N'$2a$10$QzuEAqCRgBt6HVKxtdjmCe2Cd7JkIpcXNW84q.oPwQRXTDglDaDiG', 1, 1),
(N'Nguyễn Văn An',      N'user1',     N'user1@example.com',     N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2),
(N'Lê Thị Bình',        N'user2',     N'user2@example.com',     N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2),
(N'Phạm Minh Châu',     N'chau.pm',   N'chau.pm@example.com',   N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2),
(N'Hoàng Đức Dũng',     N'dung.hd',   N'dung.hd@example.com',   N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2),
(N'Võ Thị Én',          N'en.vt',     N'en.vt@example.com',     N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2),
(N'Đặng Quốc Phong',    N'phong.dq',  N'phong.dq@example.com',  N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 0, 2),
(N'Bùi Thu Giang',      N'giang.bt',  N'giang.bt@example.com',  N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2),
(N'Ngô Thanh Hải',      N'hai.nt',    N'hai.nt@example.com',    N'$2a$10$AP1nIpnYhziefL2gmUlHz.SNEKQovKkDkwuWJJpSq3WXTdDgwnxz6', 1, 2);
GO

INSERT INTO dbo.categories (name, images, description, status) VALUES
(N'Điện thoại',          N'/static/images/categories/dien-thoai.svg',  N'Điện thoại thông minh các hãng',          1),
(N'Laptop',              N'/static/images/categories/laptop.svg',      N'Máy tính xách tay văn phòng, gaming',      1),
(N'Máy tính bảng',       N'/static/images/categories/tablet.svg',      N'iPad, tablet Android',                     1),
(N'Đồng hồ thông minh',  N'/static/images/categories/dong-ho.svg',     N'Smartwatch, vòng đeo sức khỏe',            1),
(N'Tai nghe',            N'/static/images/categories/tai-nghe.svg',    N'Tai nghe có dây, không dây, chống ồn',     1),
(N'Loa Bluetooth',       N'/static/images/categories/loa.svg',         N'Loa di động, loa thông minh',              1),
(N'Bàn phím',            N'/static/images/categories/ban-phim.svg',    N'Bàn phím cơ, bàn phím văn phòng',          1),
(N'Chuột máy tính',      N'/static/images/categories/chuot.svg',       N'Chuột gaming, chuột không dây',            1),
(N'Màn hình',            N'/static/images/categories/man-hinh.svg',    N'Màn hình máy tính các kích thước',         1),
(N'Máy ảnh',             N'/static/images/categories/may-anh.svg',     N'Máy ảnh kỹ thuật số, mirrorless',          0),
(N'Phụ kiện',            N'/static/images/categories/phu-kien.svg',    N'Sạc, cáp, ốp lưng, giá đỡ',                1),
(N'Thiết bị mạng',       N'/static/images/categories/mang.svg',        N'Router, bộ phát Wi-Fi, switch',            1);
GO
