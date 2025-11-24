--6.1. quản lý người dùng và quyền truy cập
-- 1. Tạo đăng nhập (Login) trên SQL Server
CREATE LOGIN NhanVienCNTT WITH PASSWORD = '123@CNTT';

-- Tạo user trong cơ sở dữ liệu và liên kết với login
USE QL_ThietBiVanPhong;
CREATE USER NhanVienCNTT FOR LOGIN NhanVienCNTT;

-- 2. Cấp quyền SELECT, INSERT trên bảng THIETBI
GRANT SELECT, INSERT ON THIETBI TO NhanVienCNTT;

-- Cho phép người dùng xem thông tin nhân viên nhưng không được chỉnh sửa
GRANT SELECT ON NH-- =========================================================
-- 1. XÓA CƠ SỞ DỮ LIỆU CŨ (NẾU TỒN TẠI)
-- =========================================================
DROP DATABASE IF EXISTS QL_ThietBiVanPhong;
GO


-- =========================================================
-- 2. TẠO CƠ SỞ DỮ LIỆU MỚI
-- =========================================================
CREATE DATABASE QL_ThietBiVanPhong;
GO

USE QL_ThietBiVanPhong;
GO


-- =========================================================
-- 3. XÓA BẢNG CŨ (NẾU TỒN TẠI)
-- =========================================================
DROP TABLE IF EXISTS BAOTRI;
DROP TABLE IF EXISTS THIETBI;
DROP TABLE IF EXISTS NHANVIEN;
DROP TABLE IF EXISTS PHONGBAN;
GO


-- =========================================================
-- 4. BẢNG: PHONGBAN
-- =========================================================
CREATE TABLE PHONGBAN (
    MaPhongBan CHAR(10) PRIMARY KEY,
    TenPhongBan NVARCHAR(100) NOT NULL
);
GO


-- =========================================================
-- 5. BẢNG: NHANVIEN
-- =========================================================
CREATE TABLE NHANVIEN (
    MaNhanVien CHAR(10) PRIMARY KEY,
    TenNhanVien NVARCHAR(100) NOT NULL,
    MaPhongBan CHAR(10) NOT NULL,
    FOREIGN KEY (MaPhongBan) REFERENCES PHONGBAN(MaPhongBan)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
GO


-- =========================================================
-- 6. BẢNG: THIETBI
-- =========================================================
CREATE TABLE THIETBI (
    MaThietBi CHAR(10) PRIMARY KEY,
    TenThietBi NVARCHAR(100) NOT NULL,
    Loai NVARCHAR(50),
    DonViTinh NVARCHAR(20),
    MaNhanVien CHAR(10),
    FOREIGN KEY (MaNhanVien) REFERENCES NHANVIEN(MaNhanVien)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
GO


-- =========================================================
-- 7. BẢNG: BAOTRI
-- =========================================================
CREATE TABLE BAOTRI (
    MaBaoTri CHAR(10) PRIMARY KEY,
    MaThietBi CHAR(10) NOT NULL,
    NgayBaoTri DATE NOT NULL,
    NoiDung NVARCHAR(200),
    ChiPhi DECIMAL(12,2),
    FOREIGN KEY (MaThietBi) REFERENCES THIETBI(MaThietBi)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
GO


-- =========================================================
-- 8. CHÈN DỮ LIỆU MẪU
-- =========================================================

-- PHÒNG BAN
INSERT INTO PHONGBAN VALUES
('PB01', N'Hành chính - Nhân sự'),
('PB02', N'Kế toán'),
('PB03', N'Công nghệ thông tin');

-- NHÂN VIÊN
INSERT INTO NHANVIEN VALUES
('NV01', N'Nguyễn Văn A', 'PB01'),
('NV02', N'Trần Thị B', 'PB02'),
('NV03', N'Lê Văn C', 'PB03');

-- THIẾT BỊ
INSERT INTO THIETBI VALUES
('TB01', N'Máy in Canon 2900', N'Máy in', N'Chiếc', 'NV01'),
('TB02', N'Máy tính Dell Optiplex', N'Máy tính', N'Bộ', 'NV03'),
('TB03', N'Máy lạnh Panasonic', N'Máy lạnh', N'Chiếc', 'NV02');

-- BẢO TRÌ
INSERT INTO BAOTRI VALUES
('BT01', 'TB01', '2024-05-12', N'Thay hộp mực', 350000),
('BT02', 'TB02', '2024-07-20', N'Nâng cấp RAM', 800000),
('BT03', 'TB03', '2024-09-10', N'Vệ sinh định kỳ', 200000);
GO


-- =========================================================
-- 9. KIỂM TRA DỮ LIỆU
-- =========================================================
SELECT * FROM PHONGBAN;
SELECT * FROM NHANVIEN;
SELECT * FROM THIETBI;
SELECT * FROM BAOTRI;
GO
ANVIEN TO NhanVienCNTT;

-- 3. Thu hồi quyền INSERT trên bảng THIETBI
REVOKE INSERT ON THIETBI FROM NhanVienCNTT;

-- 4. Tạo vai trò mới dành cho nhân viên bảo trì
CREATE ROLE BaoTriRole;

-- Gán quyền cho role
GRANT SELECT, UPDATE ON BAOTRI TO BaoTriRole;

-- Thêm người dùng vào role
EXEC sp_addrolemember 'BaoTriRole', 'NhanVienCNTT';


--6.2. Bảo mật cơ sở dữ liệu
-- 1. Tạo View chỉ hiển thị thông tin cơ bản của nhân viên
CREATE VIEW vw_NhanVien_CoBan AS
SELECT MaNhanVien, TenNhanVien
FROM NHANVIEN;

-- 2. Mã hóa dữ liệu (ví dụ: tên nhân viên)
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'P@ssword123';

CREATE CERTIFICATE Cert_BaoMat
WITH SUBJECT = 'Ma hoa thong tin nhan vien';

CREATE SYMMETRIC KEY Key_NhanVien
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE Cert_BaoMat;

OPEN SYMMETRIC KEY Key_NhanVien DECRYPTION BY CERTIFICATE Cert_BaoMat;
UPDATE NHANVIEN
SET TenNhanVien = EncryptByKey(Key_GUID('Key_NhanVien'), TenNhanVien);
CLOSE SYMMETRIC KEY Key_NhanVien;

-- 3. Tạo Schema riêng cho dữ liệu bảo trì
CREATE SCHEMA BaoTri AUTHORIZATION dbo;
ALTER SCHEMA BaoTri TRANSFER dbo.BAOTRI;


--6.3. Quản lý sao lưu và phục hồi
-- 1. Sao lưu toàn bộ cơ sở dữ liệu
BACKUP DATABASE QL_ThietBiVanPhong
TO DISK = 'D:\Backup\QL_ThietBiVanPhong_FULL.bak'
WITH INIT, COMPRESSION, NAME = 'Full Backup QL_ThietBiVanPhong';

-- 2. Phục hồi lại từ file sao lưu
USE master;
ALTER DATABASE QL_ThietBiVanPhong SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE QL_ThietBiVanPhong
FROM DISK = 'D:\Backup\QL_ThietBiVanPhong_FULL.bak'
WITH REPLACE;
ALTER DATABASE QL_ThietBiVanPhong SET MULTI_USER;

--6.4. Quản lý hiệu suất cơ sở dữ liệu
-- Tạo chỉ mục để tăng tốc tìm kiếm thiết bị
CREATE INDEX IDX_TenThietBi ON THIETBI(TenThietBi);
