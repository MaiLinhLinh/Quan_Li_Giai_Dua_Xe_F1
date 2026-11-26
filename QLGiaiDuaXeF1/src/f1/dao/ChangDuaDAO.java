package f1.dao;

import f1.model.ChangDua;
import f1.model.DoiDua;
import f1.model.MuaGiai;
import f1.model.TayDua;
import f1.model.TayDuaDangKi;
import f1.model.TayDuaDoiDua;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;

public class ChangDuaDAO extends DAO {

    public ArrayList<ChangDua> layDSChangDua(MuaGiai muaGiai) throws SQLException {
        ArrayList<ChangDua> danhSach = new ArrayList<ChangDua>();
        if (muaGiai == null) {
            return danhSach;
        }

        // Module 3 chỉ cần danh sách chặng cơ bản của mùa giải để người dùng chọn mốc BXH.
        String sql = "SELECT id, tenChangDua, soVongDua, diaDiem, thoiGianToChuc, ngayBatDauDangKi, "
                + "ngayHetHanDangKi, tienThuongCoSo FROM tblChangDua "
                + "WHERE muaGiaiId = ? ORDER BY thoiGianToChuc";

        try (Connection cn = getConnection();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, muaGiai.getId());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChangDua changDua = new ChangDua();
                    changDua.setId(rs.getInt("id"));
                    changDua.setTenChangDua(rs.getString("tenChangDua"));
                    changDua.setSoVongDua(rs.getInt("soVongDua"));
                    changDua.setDiaDiem(rs.getString("diaDiem"));
                    changDua.setThoiGianToChuc(rs.getDate("thoiGianToChuc").toLocalDate());
                    changDua.setNgayBatDauDangKi(rs.getDate("ngayBatDauDangKi").toLocalDate());
                    changDua.setNgayHetHanDangKi(rs.getDate("ngayHetHanDangKi").toLocalDate());
                    changDua.setTienThuongCoSo(rs.getDouble("tienThuongCoSo"));
                    changDua.setMuaGiai(muaGiai);
                    danhSach.add(changDua);
                }
            }
        }

        return danhSach;
    }

    public ArrayList<ChangDua> layDSKQChangDua(TayDua tayDua, ChangDua changDua) throws SQLException {
        ArrayList<ChangDua> danhSach = new ArrayList<ChangDua>();
        if (tayDua == null || changDua == null) {
            return danhSach;
        }

        /*
           Chỉ chọn các chặng từ đầu mùa đến chặng mốc mà tay đua đầu vào đã có kết quả.
           Sau đó JOIN toàn bộ đăng kí có kết quả tại từng chặng đó để ChangDua mang sẵn
           bảng xếp hạng chặng, đúng luồng gdKQChangDua.jsp -> gdBXHTayDua.jsp.
        */
        String sql = "SELECT cd.id AS changDuaId, cd.tenChangDua, cd.soVongDua, cd.diaDiem, cd.thoiGianToChuc, "
                + "cd.ngayBatDauDangKi, cd.ngayHetHanDangKi, cd.tienThuongCoSo, "
                + "mg.id AS muaGiaiId, mg.tenMuaGiai, mg.namToChuc, mg.ngayBatDau AS muaGiaiNgayBatDau, "
                + "mg.ngayKetThuc AS muaGiaiNgayKetThuc, "
                + "dk.id AS dangKiId, dk.thuHangVeDich, dk.diemChang, dk.thoiGianHoanThanh, "
                + "dk.soVongHoanThanh, dk.trangThai, "
                + "tddd.id AS tayDuaDoiDuaId, tddd.ngayBatDau AS ngayBatDauDoi, "
                + "tddd.ngayKetThuc AS ngayKetThucDoi, "
                + "td.thanhVienHeThongid AS tayDuaId, td.hoTen, td.ngaySinh, td.quocTich, td.soHieuTayDua, "
                + "dd.thanhVienHeThongid AS doiDuaId, dd.tenDoiDua, dd.hang, dd.moTa "
                + "FROM tblChangDua cd "
                + "INNER JOIN tblMuaGiai mg ON cd.muaGiaiId = mg.id "
                + "INNER JOIN tblTayDuaDangKi dk ON dk.changDuaId = cd.id "
                + "INNER JOIN tblTayDuaDoiDua tddd ON dk.tayDuaDoiDuaId = tddd.id "
                + "INNER JOIN tblTayDua td ON tddd.tayDuaId = td.thanhVienHeThongid "
                + "INNER JOIN tblDoiDua dd ON tddd.doiDuaId = dd.thanhVienHeThongid "
                + "WHERE cd.muaGiaiId = (SELECT muaGiaiId FROM tblChangDua WHERE id = ?) "
                + "AND cd.thoiGianToChuc <= (SELECT thoiGianToChuc FROM tblChangDua WHERE id = ?) "
                + "AND dk.trangThai IS NOT NULL "
                + "AND cd.id IN ( "
                + "    SELECT dkChon.changDuaId "
                + "    FROM tblTayDuaDangKi dkChon "
                + "    INNER JOIN tblTayDuaDoiDua tdddChon ON dkChon.tayDuaDoiDuaId = tdddChon.id "
                + "    WHERE tdddChon.tayDuaId = ? AND dkChon.trangThai IS NOT NULL "
                + ") "
                + "ORDER BY cd.thoiGianToChuc, "
                + "CASE WHEN dk.thuHangVeDich IS NULL THEN 1 ELSE 0 END, dk.thuHangVeDich, td.hoTen";

        try (Connection cn = getConnection();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, changDua.getId());
            ps.setInt(2, changDua.getId());
            ps.setInt(3, tayDua.getId());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChangDua changDuaKetQua = null;
                    int changDuaId = rs.getInt("changDuaId");

                    // Một chặng có nhiều dòng SQL vì có nhiều tay đua có kết quả tại chặng đó.
                    for (ChangDua item : danhSach) {
                        if (item.getId() == changDuaId) {
                            changDuaKetQua = item;
                            break;
                        }
                    }

                    if (changDuaKetQua == null) {
                        MuaGiai muaGiai = new MuaGiai();
                        muaGiai.setId(rs.getInt("muaGiaiId"));
                        muaGiai.setTenMuaGiai(rs.getString("tenMuaGiai"));
                        muaGiai.setNamToChuc(rs.getInt("namToChuc"));
                        muaGiai.setNgayBatDau(rs.getDate("muaGiaiNgayBatDau").toLocalDate());
                        muaGiai.setNgayKetThuc(rs.getDate("muaGiaiNgayKetThuc").toLocalDate());

                        changDuaKetQua = new ChangDua();
                        changDuaKetQua.setId(changDuaId);
                        changDuaKetQua.setTenChangDua(rs.getString("tenChangDua"));
                        changDuaKetQua.setSoVongDua(rs.getInt("soVongDua"));
                        changDuaKetQua.setDiaDiem(rs.getString("diaDiem"));
                        changDuaKetQua.setThoiGianToChuc(rs.getDate("thoiGianToChuc").toLocalDate());
                        changDuaKetQua.setNgayBatDauDangKi(rs.getDate("ngayBatDauDangKi").toLocalDate());
                        changDuaKetQua.setNgayHetHanDangKi(rs.getDate("ngayHetHanDangKi").toLocalDate());
                        changDuaKetQua.setTienThuongCoSo(rs.getDouble("tienThuongCoSo"));
                        changDuaKetQua.setMuaGiai(muaGiai);
                        danhSach.add(changDuaKetQua);
                    }

                    TayDua tayDuaKetQua = new TayDua();
                    tayDuaKetQua.setId(rs.getInt("tayDuaId"));
                    tayDuaKetQua.setHoTen(rs.getString("hoTen"));
                    tayDuaKetQua.setNgaySinh(rs.getDate("ngaySinh").toLocalDate());
                    tayDuaKetQua.setQuocTich(rs.getString("quocTich"));
                    tayDuaKetQua.setSoHieuTayDua(rs.getString("soHieuTayDua"));

                    DoiDua doiDua = new DoiDua();
                    doiDua.setId(rs.getInt("doiDuaId"));
                    doiDua.setTenDoiDua(rs.getString("tenDoiDua"));
                    doiDua.setHang(rs.getString("hang"));
                    doiDua.setMoTa(rs.getString("moTa"));

                    TayDuaDoiDua tayDuaDoiDua = new TayDuaDoiDua();
                    tayDuaDoiDua.setId(rs.getInt("tayDuaDoiDuaId"));
                    tayDuaDoiDua.setNgayBatDau(rs.getDate("ngayBatDauDoi").toLocalDate());
                    java.sql.Date ngayKetThucDoi = rs.getDate("ngayKetThucDoi");
                    if (ngayKetThucDoi != null) {
                        tayDuaDoiDua.setNgayKetThuc(ngayKetThucDoi.toLocalDate());
                    }
                    tayDuaDoiDua.setTayDua(tayDuaKetQua);
                    tayDuaDoiDua.setDoiDua(doiDua);

                    TayDuaDangKi dangKi = new TayDuaDangKi();
                    dangKi.setId(rs.getInt("dangKiId"));
                    dangKi.setThuHangVeDich((Integer) rs.getObject("thuHangVeDich"));
                    dangKi.setDiemChang((Integer) rs.getObject("diemChang"));
                    dangKi.setThoiGianHoanThanh((Integer) rs.getObject("thoiGianHoanThanh"));
                    dangKi.setSoVongHoanThanh((Integer) rs.getObject("soVongHoanThanh"));
                    dangKi.setTrangThai(rs.getString("trangThai"));
                    dangKi.setChangDua(changDuaKetQua);
                    dangKi.setTayDuaDoiDua(tayDuaDoiDua);

                    tayDuaDoiDua.getTayDuaDangKi().add(dangKi);
                    changDuaKetQua.getTayDuaDangKi().add(dangKi);
                }
            }
        }

        return danhSach;
    }

    public ArrayList<ChangDua> timChangDua(String tuKhoa, MuaGiai muaGiai) throws SQLException {
        ArrayList<ChangDua> danhSach = new ArrayList<>();
        if (muaGiai == null) {
            return danhSach;
        }

        // Chỉ tìm chặng thuộc mùa giải người dùng đang chọn.
        String keyword = "%" + (tuKhoa == null ? "" : tuKhoa.trim()) + "%";
        String sql = "SELECT id, tenChangDua, soVongDua, diaDiem, thoiGianToChuc, ngayBatDauDangKi, "
                + "ngayHetHanDangKi, tienThuongCoSo FROM tblChangDua "
                + "WHERE muaGiaiId = ? AND (tenChangDua LIKE ? OR diaDiem LIKE ?) "
                + "ORDER BY thoiGianToChuc";

        try (Connection cn = getConnection();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, muaGiai.getId());
            ps.setString(2, keyword);
            ps.setString(3, keyword);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChangDua changDua = new ChangDua();
                    changDua.setId(rs.getInt("id"));
                    changDua.setTenChangDua(rs.getString("tenChangDua"));
                    changDua.setSoVongDua(rs.getInt("soVongDua"));
                    changDua.setDiaDiem(rs.getString("diaDiem"));
                    changDua.setThoiGianToChuc(rs.getDate("thoiGianToChuc").toLocalDate());
                    changDua.setNgayBatDauDangKi(rs.getDate("ngayBatDauDangKi").toLocalDate());
                    changDua.setNgayHetHanDangKi(rs.getDate("ngayHetHanDangKi").toLocalDate());
                    changDua.setTienThuongCoSo(rs.getDouble("tienThuongCoSo"));
                    changDua.setMuaGiai(muaGiai);

                    LocalDate homNay = LocalDate.now();
                    if (homNay.isBefore(changDua.getNgayBatDauDangKi())) {
                        changDua.setTrangThaiDangKi("Chưa mở");
                    } else if (homNay.isAfter(changDua.getNgayHetHanDangKi())) {
                        changDua.setTrangThaiDangKi("Kết thúc");
                    } else {
                        changDua.setTrangThaiDangKi("Đang mở");
                    }

                    danhSach.add(changDua);
                }
            }
        }
        return danhSach;
    }

    public boolean capNhatChangDua(ChangDua changDua) throws SQLException {
        // Mỗi đội đăng ký đúng hai tay đua cho một chặng.
        if (changDua == null || changDua.getTayDuaDangKi() == null || changDua.getTayDuaDangKi().size() != 2) {
            return false;
        }

        TayDuaDangKi dangKiDauTien = changDua.getTayDuaDangKi().get(0);
        if (dangKiDauTien == null || dangKiDauTien.getTayDuaDoiDua() == null
                || dangKiDauTien.getTayDuaDoiDua().getDoiDua() == null) {
            return false;
        }

        int doiDuaId = dangKiDauTien.getTayDuaDoiDua().getDoiDua().getId();
        // Chỉ xóa đăng ký cũ của đội đang cập nhật, không ảnh hưởng các đội khác trong chặng.
        String sqlXoa = "DELETE dk FROM tblTayDuaDangKi dk "
                + "INNER JOIN tblTayDuaDoiDua tddd ON dk.tayDuaDoiDuaId = tddd.id "
                + "WHERE dk.changDuaId = ? AND tddd.doiDuaId = ?";
        String sqlThem = "INSERT INTO tblTayDuaDangKi(changDuaId, tayDuaDoiDuaId) VALUES(?, ?)";

        try (Connection cn = getConnection()) {
            cn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = cn.prepareStatement(sqlXoa)) {
                    ps.setInt(1, changDua.getId());
                    ps.setInt(2, doiDuaId);
                    ps.executeUpdate();
                }

                try (PreparedStatement ps = cn.prepareStatement(sqlThem)) {
                    // Hai tay đua được chọn phải cùng thuộc một đội.
                    for (TayDuaDangKi dangKi : changDua.getTayDuaDangKi()) {
                        if (dangKi == null || dangKi.getTayDuaDoiDua() == null
                                || dangKi.getTayDuaDoiDua().getDoiDua() == null
                                || dangKi.getTayDuaDoiDua().getDoiDua().getId() != doiDuaId) {
                            cn.rollback();
                            return false;
                        }
                        ps.setInt(1, changDua.getId());
                        ps.setInt(2, dangKi.getTayDuaDoiDua().getId());
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }

                cn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                // DELETE và INSERT là một transaction để tránh mất đăng ký cũ nếu thêm mới lỗi.
                try {
                    cn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }
                throw e;
            }
        }
    }
}
