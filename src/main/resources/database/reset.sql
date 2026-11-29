/* =====================================================================
   !!! CẢNH BÁO: THAO TÁC XÓA DỮ LIỆU !!!
   Script này XÓA TOÀN BỘ bảng users, categories, roles cùng mọi dữ liệu bên trong
   (kể cả tài khoản đã đăng ký và category đã thêm). Không thể hoàn tác.
   Chỉ dùng khi muốn làm lại dữ liệu từ đầu để kiểm thử. Sau đó chạy lại:
     sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i reset.sql
     sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i schema.sql
     sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i data.sql
   Ứng dụng KHÔNG BAO GIỜ tự chạy file này.
   ===================================================================== */
USE SpringBootJspManagement;
GO
IF OBJECT_ID(N'dbo.users', N'U') IS NOT NULL DROP TABLE dbo.users;          -- bảng con (có khóa ngoại) xóa trước
IF OBJECT_ID(N'dbo.categories', N'U') IS NOT NULL DROP TABLE dbo.categories;
IF OBJECT_ID(N'dbo.roles', N'U') IS NOT NULL DROP TABLE dbo.roles;
GO
PRINT N'Đã xóa các bảng. Chạy schema.sql rồi data.sql để tạo lại.';
GO
