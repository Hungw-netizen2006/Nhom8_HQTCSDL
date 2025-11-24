-- 5.2.Tạo view hiển thị thông tin thiết bị cùng nhân viên và phòng ban
CREATE VIEW ThongTinThietBi AS
SELECT
    TB.MaThietBi,
    TB.TenThietBi,
    TB.Loai,
    TB.DonViTinh,
    NV.TenNhanVien,
    PB.TenPhongBan
FROM 
    THIETBI TB
JOIN 
    NHANVIEN NV ON TB.MaNhanVien = NV.MaNhanVien
JOIN 
    PHONGBAN PB ON NV.MaPhongBan = PB.MaPhongBan;
GO

-- Gọi view
SELECT * FROM vThongTinThietBi;
GO

--5.3. Thủ tục 
-- Tạo thủ tục thêm thiết bị
CREATE PROCEDURE sp_ThemThietBi
    @MaThietBi CHAR(10),
    @TenThietBi NVARCHAR(100),
    @Loai NVARCHAR(50),
    @DonViTinh NVARCHAR(20),
    @MaNhanVien CHAR(10)
AS
BEGIN
    -- Chèn dữ liệu vào bảng THIETBI
    INSERT INTO THIETBI (MaThietBi, TenThietBi, Loai, DonViTinh, MaNhanVien)
    VALUES (@MaThietBi, @TenThietBi, @Loai, @DonViTinh, @MaNhanVien);
END;
GO

-- Gọi thủ tục để thêm một thiết bị mới (Ví dụ)
EXEC sp_ThemThietBi 
    'TB04', 
    N'Máy chiếu Sony', 
    N'Máy chiếu', 
    N'Chiếc', 
    'NV01';
GO

-- Kiểm tra dữ liệu sau khi thêm
SELECT * FROM THIETBI;
GO
--5.4. Hàm người dùng định nghĩa (User Defined Function)
-- Hàm tính tổng chi phí bảo trì cho một thiết bị
CREATE FUNCTION fn_TinhTongChiPhiBaoTri (@MaThietBi CHAR(10))
RETURNS DECIMAL(12,2)
AS
BEGIN
    -- Khai báo biến để lưu tổng chi phí
    DECLARE @TongChiPhi DECIMAL(12,2);

    -- Tính tổng ChiPhi từ bảng BAOTRI
    SELECT @TongChiPhi = SUM(ChiPhi)
    FROM BAOTRI
    WHERE MaThietBi = @MaThietBi;

    -- Trả về tổng chi phí. Nếu SUM trả về NULL (thiết bị không có chi phí bảo trì), thì trả về 0.
    RETURN ISNULL(@TongChiPhi, 0);
END;
GO

-- Gọi hàm
SELECT dbo.fn_TinhTongChiPhiBaoTri('TB01') AS TongChiPhiTB01;
GO


-- 5.5.Trigger ngăn xóa phòng ban còn nhân viên
CREATE TRIGGER trg_KhongXoaPhongBanCoNhanVien
ON PHONGBAN
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT * FROM NHANVIEN
        WHERE MaPhongBan IN (SELECT MaPhongBan FROM DELETED)
    )
    BEGIN
        RAISERROR(N'Không thể xóa phòng ban vì vẫn còn nhân viên trực thuộc.', 16, 1);
        ROLLBACK TRANSACTION;
    END
    ELSE
    BEGIN
        DELETE FROM PHONGBAN WHERE MaPhongBan IN (SELECT MaPhongBan FROM DELETED);
    END
END;
GO

-- Gọi trigger (kiểm tra)
DELETE FROM PHONGBAN WHERE MaPhongBan = 'PB01';
