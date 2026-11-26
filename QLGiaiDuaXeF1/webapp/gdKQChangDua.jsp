<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, f1.dao.ChangDuaDAO, f1.model.ChangDua, f1.model.TayDuaDangKi, f1.model.ThongKeKetQua, f1.util.DateUtil, f1.util.HtmlUtil" %>
<%@ include file="/WEB-INF/jspf/auth.jspf" %>
<%
    ChangDua changDuaMoc = (ChangDua) session.getAttribute("changDuaMocM3");
    ArrayList<ThongKeKetQua> bxhTichLuy = (ArrayList<ThongKeKetQua>) session.getAttribute("bxhTichLuyM3");
    ThongKeKetQua tayDua = null;
    String loi = null;

    try {
        int tayDuaId = Integer.parseInt(request.getParameter("tayDuaId"));
        if (bxhTichLuy != null) {
            for (ThongKeKetQua item : bxhTichLuy) {
                if (item.getId() == tayDuaId) {
                    tayDua = item;
                    break;
                }
            }
        }
    } catch (Exception e) {
        loi = "Tay đua được chọn không hợp lệ.";
    }

    if (changDuaMoc == null || tayDua == null) {
        session.setAttribute("module3Error", loi == null ? "Hãy chọn tay đua từ bảng xếp hạng trước." : loi);
        response.sendRedirect(request.getContextPath() + "/gdChonMuaGiai.jsp");
        return;
    }

    ArrayList<ChangDua> danhSach = new ArrayList<ChangDua>();
    try {
        danhSach = new ChangDuaDAO().layDSKQChangDua(tayDua, changDuaMoc);
        session.setAttribute("dsKQChangM3", danhSach);
        session.setAttribute("tayDuaM3", tayDua);
    } catch (Exception e) {
        e.printStackTrace();
        loi = "Không tải được kết quả theo chặng của tay đua.";
    }

    request.setAttribute("pageTitle", "Kết quả theo chặng của tay đua");
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<nav class="mb-5 text-sm font-medium text-slate-500" aria-label="Điều hướng">
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChinhBTC.jsp">Trang chủ</a>
    <span class="mx-2 text-slate-300">/</span>
    <span class="text-slate-700">Kết quả theo chặng</span>
</nav>

<section class="mb-8 border-b border-slate-200 pb-6">
    <p class="page-kicker">Chức năng 3 · <%= HtmlUtil.escape(tayDua.getHoTen()) %></p>
    <h1 class="mt-1 text-3xl font-extrabold tracking-tight text-slate-900">Kết quả theo chặng</h1>
    <p class="mt-2 text-slate-500">Các kết quả của tay đua từ chặng đầu mùa đến <span class="font-semibold"><%= HtmlUtil.escape(changDuaMoc.getTenChangDua()) %></span>. Nhấn đúp một chặng để xem BXH chi tiết.</p>
</section>

<% if (loi != null) { %>
    <div class="mb-6 rounded-lg border border-red-300 bg-red-50 px-4 py-3 text-sm text-red-800"><%= HtmlUtil.escape(loi) %></div>
<% } %>

<section class="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
    <div class="border-b border-slate-200 px-5 py-5 sm:px-6">
        <h2 class="text-lg font-bold text-slate-900">Chặng đua đã tham gia</h2>
        <p class="mt-1 text-sm text-slate-500">Tay đua: <span class="font-semibold"><%= HtmlUtil.escape(tayDua.getHoTen()) %></span> · Số hiệu <span class="font-semibold"><%= HtmlUtil.escape(tayDua.getSoHieuTayDua()) %></span>.</p>
    </div>
    <div class="p-5 sm:p-6">
        <div class="overflow-x-auto rounded-lg border border-slate-200">
            <table class="w-full table-f1 border-collapse">
                <thead>
                    <tr>
                        <th class="w-16">TT</th>
                        <th>Mã chặng</th>
                        <th>Tên chặng</th>
                        <th>Số vòng đua</th>
                        <th>Địa điểm</th>
                        <th>Thời gian</th>
                        <th class="text-center">Thứ hạng về đích</th>
                        <th class="text-right">Điểm chặng</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (danhSach.isEmpty()) { %>
                        <tr><td colspan="8" class="px-4 py-12 text-center text-slate-500">Tay đua chưa có kết quả tại các chặng đến mốc đã chọn.</td></tr>
                    <% } else { int stt = 1; for (ChangDua changDua : danhSach) {
                        TayDuaDangKi ketQua = null;
                        for (TayDuaDangKi item : changDua.getTayDuaDangKi()) {
                            if (item.getTayDuaDoiDua().getTayDua().getId() == tayDua.getId()) {
                                ketQua = item;
                                break;
                            }
                        }
                    %>
                        <tr class="cursor-pointer" title="Nhấn đúp để xem BXH chặng"
                            ondblclick="window.location.href='<%= ctx %>/gdBXHTayDua.jsp?changDuaId=<%= changDua.getId() %>'">
                            <td><%= stt++ %></td>
                            <td class="font-mono font-semibold">C<%= changDua.getId() %></td>
                            <td class="font-semibold text-slate-900"><%= HtmlUtil.escape(changDua.getTenChangDua()) %></td>
                            <td><%= changDua.getSoVongDua() %></td>
                            <td><%= HtmlUtil.escape(changDua.getDiaDiem()) %></td>
                            <td><%= DateUtil.format(changDua.getThoiGianToChuc()) %></td>
                            <td class="text-center font-bold"><%= ketQua == null || ketQua.getThuHangVeDich() == null ? "-" : ketQua.getThuHangVeDich() %></td>
                            <td class="text-right font-bold text-red-600"><%= ketQua == null || ketQua.getDiemChang() == null ? "0" : ketQua.getDiemChang() %></td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
        <div class="mt-5 border-t border-slate-200 pt-5">
            <a href="<%= ctx %>/gdBXHTichLuy.jsp?changDuaId=<%= changDuaMoc.getId() %>" class="text-sm font-semibold text-slate-600 hover:text-slate-900">← Quay lại BXH tích lũy</a>
        </div>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
