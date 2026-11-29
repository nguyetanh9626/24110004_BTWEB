/* =====================================================================
   SpringBoot_JSP_Management - SQL Server
   Tạo database + bảng. AN TOÀN KHI CHẠY LẠI: chỉ tạo những gì chưa có,
   KHÔNG xóa bảng / dữ liệu đang tồn tại.
   Chạy bằng SSMS hoặc:
     sqlcmd -S localhost\SQLEXPRESS -E -f 65001 -i schema.sql
   (Muốn xóa sạch để làm lại từ đầu: xem reset.sql - thao tác XÓA DỮ LIỆU)
   ===================================================================== */
IF DB_ID(N'SpringBootJspManagement') IS NULL
    CREATE DATABASE SpringBootJspManagement COLLATE Vietnamese_CI_AS;
GO

USE SpringBootJspManagement;
GO

/* ---------- Bảng quyền ---------- */
IF OBJECT_ID(N'dbo.roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.roles (
        id    INT IDENTITY(1,1) NOT NULL,
        name  NVARCHAR(20)      NOT NULL,
        CONSTRAINT PK_roles PRIMARY KEY (id),
        CONSTRAINT UQ_roles_name UNIQUE (name)
    );
END
GO

/* ---------- Bảng tài khoản ---------- */
IF OBJECT_ID(N'dbo.users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.users (
        id          BIGINT IDENTITY(1,1) NOT NULL,
        full_name   NVARCHAR(100) NOT NULL,
        username    NVARCHAR(50)  NOT NULL,
        email       NVARCHAR(100) NOT NULL,
        password    NVARCHAR(100) NOT NULL,            -- chuỗi BCrypt, không lưu văn bản thuần
        enabled     BIT           NOT NULL CONSTRAINT DF_users_enabled DEFAULT (1),
        role_id     INT           NOT NULL,
        created_at  DATETIME2(6)  NOT NULL CONSTRAINT DF_users_created DEFAULT (SYSDATETIME()),
        CONSTRAINT PK_users PRIMARY KEY (id),
        CONSTRAINT UQ_users_username UNIQUE (username),
        CONSTRAINT UQ_users_email UNIQUE (email),
        CONSTRAINT FK_users_roles FOREIGN KEY (role_id) REFERENCES dbo.roles(id)
    );
END
GO

/* ---------- Bảng danh mục ---------- */
IF OBJECT_ID(N'dbo.categories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.categories (
        id          BIGINT IDENTITY(1,1) NOT NULL,
        name        NVARCHAR(100) NOT NULL,
        images      NVARCHAR(255) NULL,
        description NVARCHAR(500) NULL,
        status      BIT           NOT NULL CONSTRAINT DF_categories_status DEFAULT (1),
        created_at  DATETIME2(6)  NOT NULL CONSTRAINT DF_categories_created DEFAULT (SYSDATETIME()),
        CONSTRAINT PK_categories PRIMARY KEY (id),
        CONSTRAINT UQ_categories_name UNIQUE (name)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_users_full_name' AND object_id = OBJECT_ID(N'dbo.users'))
    CREATE INDEX IX_users_full_name ON dbo.users(full_name);
GO
