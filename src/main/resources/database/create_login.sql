/* =====================================================================
   (Tùy chọn) Tạo SQL login riêng cho ứng dụng, chỉ có quyền trên database của project.
   Mật khẩu truyền qua biến sqlcmd, KHÔNG ghi cứng vào file:
     sqlcmd -S localhost\SQLEXPRESS -E -v APP_PASSWORD="MatKhauManh@123" -i create_login.sql
   Sau đó ghi user/password vào src/main/resources/application-local.properties.
   Yêu cầu: SQL Server bật chế độ "SQL Server and Windows Authentication" và TCP/IP cổng 1433.
   ===================================================================== */
USE master;
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'jsp_app')
    CREATE LOGIN jsp_app WITH PASSWORD = N'$(APP_PASSWORD)', CHECK_POLICY = OFF, DEFAULT_DATABASE = SpringBootJspManagement;
ELSE
    ALTER LOGIN jsp_app WITH PASSWORD = N'$(APP_PASSWORD)';
GO
USE SpringBootJspManagement;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'jsp_app')
    CREATE USER jsp_app FOR LOGIN jsp_app;
GO
ALTER ROLE db_datareader ADD MEMBER jsp_app;
ALTER ROLE db_datawriter ADD MEMBER jsp_app;
ALTER ROLE db_ddladmin  ADD MEMBER jsp_app;
GO
