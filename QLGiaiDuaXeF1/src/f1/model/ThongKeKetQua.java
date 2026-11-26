package f1.model;

import java.util.ArrayList;

public class ThongKeKetQua extends TayDua {
    private int tongDiem;
    private int thuHangTong;
    private int tongTGian;
    private ArrayList<Integer> tkThuHangChang = new ArrayList<Integer>();

    public ThongKeKetQua() {
    }

    public int getTongDiem() {
        return tongDiem;
    }

    public void setTongDiem(int tongDiem) {
        this.tongDiem = tongDiem;
    }

    public int getThuHangTong() {
        return thuHangTong;
    }

    public void setThuHangTong(int thuHangTong) {
        this.thuHangTong = thuHangTong;
    }

    public int getTongTGian() {
        return tongTGian;
    }

    public void setTongTGian(int tongTGian) {
        this.tongTGian = tongTGian;
    }

    public ArrayList<Integer> getTkThuHangChang() {
        return tkThuHangChang;
    }

    public void setTkThuHangChang(ArrayList<Integer> tkThuHangChang) {
        this.tkThuHangChang = tkThuHangChang;
    }
}
