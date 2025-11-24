-- ============================================
-- 1. XÓA CƠ SỞ DỮ LIỆU CŨ (NẾU TỒN TẠI)
-- ============================================
IF EXISTS(SELECT name FROM sys.databases WHERE name = N'QL_ThietBiVanPhong')
BEGIN
    -- 1. Đặt CSDL vào chế độ SINGLE_USER và ngắt kết nối ngay lập tức
    ALTER DATABASE QL_ThietBiVanPhong SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    
    -- 2. Chuyển ngữ cảnh sang master 
    USE master;
    
    -- 3. Xóa CSDL
    DROP DATABASE QL_ThietBiVanPhong;
END
GO

-- ============================================
-- 2. TẠO CƠ SỞ DỮ LIỆU MỚI
-- ============================================
CREATE DATABASE QL_ThietBiVanPhong;
GO

USE QL_ThietBiVanPhong;
GO

-- ============================================
-- 3. TẠO BẢNG VÀ KHÓA (5 BẢNG ĐÚNG THEO ĐỀ BÀI)
-- ============================================

-- BẢNG 1: PHONGBAN
CREATE TABLE PHONGBAN (
    MaPhongBan CHAR(10) PRIMARY KEY,
    TenPhongBan NVARCHAR(100) NOT NULL
);
GO

-- BẢNG 2: NHANVIEN
CREATE TABLE NHANVIEN (
    MaNhanVien CHAR(10) PRIMARY KEY,
    TenNhanVien NVARCHAR(100) NOT NULL,
    MaPhongBan CHAR(10),
    CONSTRAINT FK_NV_PB FOREIGN KEY (MaPhongBan) REFERENCES PHONGBAN(MaPhongBan)
);
GO

-- BẢNG 3: THIETBI
CREATE TABLE THIETBI (
    MaThietBi CHAR(10) PRIMARY KEY,
    TenThietBi NVARCHAR(100) NOT NULL,
    Loai NVARCHAR(50),
    DonViTinh NVARCHAR(20),
    MaNhanVien CHAR(10), 
    CONSTRAINT FK_TB_NV FOREIGN KEY (MaNhanVien) REFERENCES NHANVIEN(MaNhanVien)
);
GO

-- BẢNG 4: BAOTRI
CREATE TABLE BAOTRI (
    MaBaoTri CHAR(10) PRIMARY KEY,
    MaThietBi CHAR(10),
    NgayBaoTri DATE NOT NULL,
    NoiDung NVARCHAR(200), 
    ChiPhi DECIMAL(12,2),
    CONSTRAINT FK_BT_TB FOREIGN KEY (MaThietBi) REFERENCES THIETBI(MaThietBi)
);
GO

-- BẢNG 5: MUASAM
CREATE TABLE MUASAM (
    MaMuaSam CHAR(10) PRIMARY KEY,
    MaThietBi CHAR(10),
    NgayMua DATE NOT NULL,
    GiaTri DECIMAL(12,2) NOT NULL,
    CONSTRAINT FK_MS_TB FOREIGN KEY (MaThietBi) REFERENCES THIETBI(MaThietBi)
);
GO

-- ============================================
-- 4. CHÈN DỮ LIỆU MẪU
-- ============================================
-- Dữ liệu phòng ban
INSERT INTO PHONGBAN VALUES
('PB01', N'Hành chính - Nhân sự'),
('PB02', N'Kế toán'),
('PB03', N'Công nghệ thông tin');

-- Dữ liệu nhân viên
INSERT INTO NHANVIEN VALUES
('NV01', N'Nguyễn Văn A', 'PB01'),
('NV02', N'Trần Thị B', 'PB02'),
('NV03', N'Lê Văn C', 'PB03');

-- Dữ liệu thiết bị
INSERT INTO THIETBI VALUES
('TB01', N'Máy in Canon 2900', N'Máy in', N'Chiếc', 'NV01'),
('TB02', N'Máy tính Dell Optiplex', N'Máy tính', N'Bộ', 'NV03'),
('TB03', N'Máy lạnh Panasonic', N'Máy lạnh', N'Chiếc', 'NV02');

-- Dữ liệu bảo trì
INSERT INTO BAOTRI VALUES
('BT01', 'TB01', '2024-05-12', N'Thay hộp mực', 350000),
('BT02', 'TB02', '2024-07-20', N'Nâng cấp RAM', 800000),
('BT03', 'TB03', '2024-09-10', N'Vệ sinh định kỳ', 200000);

-- Dữ liệu mua sắm
INSERT INTO MUASAM VALUES
('MS01', 'TB01', '2023-11-15', 3000000),
('MS02', 'TB02', '2023-01-20', 15000000),
('MS03', 'TB03', '2022-12-01', 12000000);
GO

-- ============================================
-- 5. KIỂM TRA DỮ LIỆU
-- ============================================
SELECT * FROM PHONGBAN;
SELECT * FROM NHANVIEN;
SELECT * FROM THIETBI;
SELECT * FROM BAOTRI;
SELECT * FROM MUASAM;
GO