/*
   Chạy cuối cùng, sau changdua.sql, doidua.sql và tayduadoidua.sql.

   Có hai đội đã đăng kí tại Nam Thành:
   - Cyber Racing: tay đua số 44 và 63.
   - Red Comet Racing: tay đua số 1 và 16.

   Cyber GP chưa có bản ghi nào tại tblTayDuaDangKi,
   nên khi tìm "Cyber" trên web sẽ thấy một đội Đã đăng kí và một đội Chưa đăng kí.
*/
USE GiaiDuaDB;
GO

DECLARE @changDuaId INT;

SELECT @changDuaId = cd.id
FROM tblChangDua cd
INNER JOIN tblMuaGiai mg ON cd.muaGiaiId = mg.id
WHERE cd.tenChangDua = N'Nam Thành'
  AND mg.tenMuaGiai = N'Mùa giải F1 2026';

IF @changDuaId IS NULL
BEGIN
    THROW 50003, N'Chưa có Nam Thành. Hãy chạy changdua.sql trước.', 1;
END

DECLARE @DuLieuDangKi TABLE (
    tenDoiDua NVARCHAR(255) NOT NULL,
    soHieuTayDua NVARCHAR(255) NOT NULL
);

INSERT INTO @DuLieuDangKi(tenDoiDua, soHieuTayDua)
VALUES
    (N'Cyber Racing', N'44'),
    (N'Cyber Racing', N'63'),
    (N'Red Comet Racing', N'1'),
    (N'Red Comet Racing', N'16');

BEGIN TRANSACTION;

/* Các cột kết quả để NULL: đây mới chỉ là đăng kí, chặng đua chưa diễn ra. */
INSERT INTO tblTayDuaDangKi(changDuaId, tayDuaDoiDuaId)
SELECT @changDuaId, tddd.id
FROM @DuLieuDangKi ddk
INNER JOIN tblDoiDua dd ON dd.tenDoiDua = ddk.tenDoiDua
INNER JOIN tblTayDua td ON td.soHieuTayDua = ddk.soHieuTayDua
INNER JOIN tblTayDuaDoiDua tddd
    ON tddd.doiDuaId = dd.thanhVienHeThongid
   AND tddd.tayDuaId = td.thanhVienHeThongid
   AND tddd.ngayKetThuc IS NULL
WHERE NOT EXISTS (
    SELECT 1
    FROM tblTayDuaDangKi dk
    WHERE dk.changDuaId = @changDuaId
      AND dk.tayDuaDoiDuaId = tddd.id
);

COMMIT TRANSACTION;
GO

SELECT cd.tenChangDua, dd.tenDoiDua, td.hoTen, td.soHieuTayDua,
       dk.thuHangVeDich, dk.diemChang, dk.thoiGianHoanThanh,
       dk.soVongHoanThanh, dk.trangThai
FROM tblTayDuaDangKi dk
INNER JOIN tblChangDua cd ON dk.changDuaId = cd.id
INNER JOIN tblTayDuaDoiDua tddd ON dk.tayDuaDoiDuaId = tddd.id
INNER JOIN tblDoiDua dd ON tddd.doiDuaId = dd.thanhVienHeThongid
INNER JOIN tblTayDua td ON tddd.tayDuaId = td.thanhVienHeThongid
WHERE cd.tenChangDua = N'Nam Thành'
ORDER BY dd.tenDoiDua, TRY_CONVERT(INT, td.soHieuTayDua);
GO

/*
   KHỐI BỔ SUNG MODULE 3: chỉ cần bôi đen và chạy riêng khối này trong SSMS.

   Tạo kết quả cho 5 tay đua khác với đăng kí mẫu tại Nam Thành:
   - Cyber Racing: số 2, số 3.
   - Cyber GP: số 4, số 81.
   - Red Comet Racing: số 7.

   Mỗi tay đua có kết quả tại cả bốn chặng đã diễn ra:
   Melbourne, Shanghai, Monaco và Silverstone.
*/
USE GiaiDuaDB;
GO

IF (
    SELECT COUNT(*)
    FROM tblChangDua
    WHERE tenChangDua IN (N'Melbourne', N'Shanghai', N'Monaco', N'Silverstone')
) <> 4
BEGIN
    THROW 50005, N'Chưa đủ bốn chặng đã diễn ra. Hãy chạy khối bổ sung trong changdua.sql trước.', 1;
END

DECLARE @KetQuaMau TABLE (
    tenChangDua NVARCHAR(255) NOT NULL,
    soHieuTayDua NVARCHAR(255) NOT NULL,
    thuHangVeDich INT NULL,
    diemChang INT NULL,
    thoiGianHoanThanh INT NULL,
    soVongHoanThanh INT NOT NULL,
    trangThai NVARCHAR(255) NOT NULL
);

INSERT INTO @KetQuaMau(
    tenChangDua,
    soHieuTayDua,
    thuHangVeDich,
    diemChang,
    thoiGianHoanThanh,
    soVongHoanThanh,
    trangThai
)
VALUES
    (N'Melbourne',  N'2',  1,    25, 5412, 58, N'Hoàn thành'),
    (N'Melbourne',  N'4',  2,    18, 5418, 58, N'Hoàn thành'),
    (N'Melbourne',  N'81', 3,    15, 5424, 58, N'Hoàn thành'),
    (N'Melbourne',  N'3',  4,    12, 5430, 58, N'Hoàn thành'),
    (N'Melbourne',  N'7',  5,    10, 5437, 58, N'Hoàn thành'),

    (N'Shanghai',   N'4',  1,    25, 5548, 56, N'Hoàn thành'),
    (N'Shanghai',   N'2',  2,    18, 5555, 56, N'Hoàn thành'),
    (N'Shanghai',   N'3',  3,    15, 5561, 56, N'Hoàn thành'),
    (N'Shanghai',   N'81', 4,    12, 5568, 56, N'Hoàn thành'),
    (N'Shanghai',   N'7',  NULL, 0,  NULL, 50, N'Bỏ cuộc'),

    (N'Monaco',     N'81', 1,    25, 6045, 78, N'Hoàn thành'),
    (N'Monaco',     N'3',  2,    18, 6051, 78, N'Hoàn thành'),
    (N'Monaco',     N'2',  3,    15, 6057, 78, N'Hoàn thành'),
    (N'Monaco',     N'4',  4,    12, 6064, 78, N'Hoàn thành'),
    (N'Monaco',     N'7',  5,    10, 6070, 78, N'Hoàn thành'),

    (N'Silverstone', N'2',  1,   25, 5715, 52, N'Hoàn thành'),
    (N'Silverstone', N'81', 2,   18, 5721, 52, N'Hoàn thành'),
    (N'Silverstone', N'4',  3,   15, 5728, 52, N'Hoàn thành'),
    (N'Silverstone', N'7',  4,   12, 5734, 52, N'Hoàn thành'),
    (N'Silverstone', N'3',  5,   10, 5740, 52, N'Hoàn thành');

BEGIN TRANSACTION;

INSERT INTO tblTayDuaDangKi(
    thuHangVeDich,
    diemChang,
    thoiGianHoanThanh,
    soVongHoanThanh,
    trangThai,
    changDuaId,
    tayDuaDoiDuaId
)
SELECT
    kq.thuHangVeDich,
    kq.diemChang,
    kq.thoiGianHoanThanh,
    kq.soVongHoanThanh,
    kq.trangThai,
    cd.id,
    tddd.id
FROM @KetQuaMau kq
INNER JOIN tblChangDua cd ON cd.tenChangDua = kq.tenChangDua
INNER JOIN tblTayDua td ON td.soHieuTayDua = kq.soHieuTayDua
INNER JOIN tblTayDuaDoiDua tddd
    ON tddd.tayDuaId = td.thanhVienHeThongid
   AND tddd.ngayBatDau <= cd.thoiGianToChuc
   AND (tddd.ngayKetThuc IS NULL OR tddd.ngayKetThuc >= cd.thoiGianToChuc)
WHERE NOT EXISTS (
    SELECT 1
    FROM tblTayDuaDangKi dk
    WHERE dk.changDuaId = cd.id
      AND dk.tayDuaDoiDuaId = tddd.id
);

COMMIT TRANSACTION;
GO

SELECT cd.tenChangDua, dd.tenDoiDua, td.hoTen, td.soHieuTayDua,
       dk.thuHangVeDich, dk.diemChang, dk.thoiGianHoanThanh,
       dk.soVongHoanThanh, dk.trangThai
FROM tblTayDuaDangKi dk
INNER JOIN tblChangDua cd ON dk.changDuaId = cd.id
INNER JOIN tblTayDuaDoiDua tddd ON dk.tayDuaDoiDuaId = tddd.id
INNER JOIN tblDoiDua dd ON tddd.doiDuaId = dd.thanhVienHeThongid
INNER JOIN tblTayDua td ON tddd.tayDuaId = td.thanhVienHeThongid
WHERE cd.tenChangDua IN (N'Melbourne', N'Shanghai', N'Monaco', N'Silverstone')
ORDER BY cd.thoiGianToChuc,
         CASE WHEN dk.thuHangVeDich IS NULL THEN 1 ELSE 0 END,
         dk.thuHangVeDich;
GO
