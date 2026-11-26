package f1.dao;

import f1.model.ChangDua;
import f1.model.ThongKeKetQua;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;

public class ThongKeKetQuaDAO extends DAO {

    public ArrayList<ThongKeKetQua> layBXHTichLuy(ChangDua changDua) throws SQLException {
        ArrayList<ThongKeKetQua> danhSach = new ArrayList<ThongKeKetQua>();
        if (changDua == null) {
            return danhSach;
        }

        /*
           Chặng đầu mùa đến chặng mốc đều phải thuộc cùng mùa giải. Chỉ lấy các bản ghi
           đã có trạng thái kết quả; các tay đua mới đăng kí nhưng chặng chưa diễn ra chưa
           được đưa vào bảng xếp hạng tích luỹ.
        */
        String sql = "SELECT td.thanhVienHeThongid AS tayDuaId, td.hoTen, td.ngaySinh, td.quocTich, td.soHieuTayDua, "
                + "dk.thuHangVeDich, dk.diemChang, dk.thoiGianHoanThanh "
                + "FROM tblTayDuaDangKi dk "
                + "INNER JOIN tblTayDuaDoiDua tddd ON dk.tayDuaDoiDuaId = tddd.id "
                + "INNER JOIN tblTayDua td ON tddd.tayDuaId = td.thanhVienHeThongid "
                + "INNER JOIN tblChangDua cd ON dk.changDuaId = cd.id "
                + "WHERE cd.muaGiaiId = (SELECT muaGiaiId FROM tblChangDua WHERE id = ?) "
                + "AND cd.thoiGianToChuc <= (SELECT thoiGianToChuc FROM tblChangDua WHERE id = ?) "
                + "AND dk.trangThai IS NOT NULL "
                + "ORDER BY td.thanhVienHeThongid, cd.thoiGianToChuc";

        try (Connection cn = getConnection();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, changDua.getId());
            ps.setInt(2, changDua.getId());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ThongKeKetQua thongKeKetQua = null;
                    int tayDuaId = rs.getInt("tayDuaId");

                    // Một tay đua có một dòng kết quả cho mỗi chặng nên cần cộng dồn vào cùng đối tượng.
                    for (ThongKeKetQua item : danhSach) {
                        if (item.getId() == tayDuaId) {
                            thongKeKetQua = item;
                            break;
                        }
                    }

                    if (thongKeKetQua == null) {
                        thongKeKetQua = new ThongKeKetQua();
                        thongKeKetQua.setId(tayDuaId);
                        thongKeKetQua.setHoTen(rs.getString("hoTen"));
                        thongKeKetQua.setNgaySinh(rs.getDate("ngaySinh").toLocalDate());
                        thongKeKetQua.setQuocTich(rs.getString("quocTich"));
                        thongKeKetQua.setSoHieuTayDua(rs.getString("soHieuTayDua"));
                        danhSach.add(thongKeKetQua);
                    }

                    Integer diemChang = (Integer) rs.getObject("diemChang");
                    Integer thoiGianHoanThanh = (Integer) rs.getObject("thoiGianHoanThanh");
                    Integer thuHangVeDich = (Integer) rs.getObject("thuHangVeDich");

                    if (diemChang != null) {
                        thongKeKetQua.setTongDiem(thongKeKetQua.getTongDiem() + diemChang);
                    }
                    if (thoiGianHoanThanh != null) {
                        thongKeKetQua.setTongTGian(thongKeKetQua.getTongTGian() + thoiGianHoanThanh);
                    }
                    thongKeKetQua.getTkThuHangChang().add(thuHangVeDich);
                }
            }
        }

        // Xếp hạng theo tổng điểm giảm dần; cùng điểm thì tổng thời gian nhỏ hơn xếp trên.
        Collections.sort(danhSach, new Comparator<ThongKeKetQua>() {
            @Override
            public int compare(ThongKeKetQua a, ThongKeKetQua b) {
                int soSanhDiem = Integer.compare(b.getTongDiem(), a.getTongDiem());
                if (soSanhDiem != 0) {
                    return soSanhDiem;
                }

                int soSanhThoiGian = Integer.compare(a.getTongTGian(), b.getTongTGian());
                if (soSanhThoiGian != 0) {
                    return soSanhThoiGian;
                }

                return a.getHoTen().compareToIgnoreCase(b.getHoTen());
            }
        });

        int thuHangTong = 1;
        for (int i = 0; i < danhSach.size(); i++) {
            if (i > 0) {
                ThongKeKetQua truocDo = danhSach.get(i - 1);
                ThongKeKetQua hienTai = danhSach.get(i);

                if (hienTai.getTongDiem() != truocDo.getTongDiem()
                        || hienTai.getTongTGian() != truocDo.getTongTGian()) {
                    thuHangTong = i + 1;
                }
            }
            danhSach.get(i).setThuHangTong(thuHangTong);
        }

        return danhSach;
    }
}
