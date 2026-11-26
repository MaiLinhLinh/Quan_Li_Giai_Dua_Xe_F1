<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, f1.model.ChangDua, f1.model.TayDuaDangKi, f1.util.HtmlUtil" %>
<%@ include file="/WEB-INF/jspf/auth.jspf" %>
<%
    ArrayList<ChangDua> dsKQChang = (ArrayList<ChangDua>) session.getAttribute("dsKQChangM3");
    ChangDua changDua = null;
    String loi = null;

    try {
        int changDuaId = Integer.parseInt(request.getParameter("changDuaId"));
        if (dsKQChang != null) {
            for (ChangDua item : dsKQChang) {
                if (item.getId() == changDuaId) {
                    changDua = item;
                    break;
                }
            }
        }
    } catch (Exception e) {
        loi = "Chặng đua được chọn không hợp lệ.";
    }

    if (changDua == null) {
        session.setAttribute("module3Error", loi == null ? "Hãy chọn chặng đua từ danh sách kết quả trước." : loi);
        response.sendRedirect(request.getContextPath() + "/gdChonMuaGiai.jsp");
        return;
    }

    request.setAttribute("pageTitle", "Bảng xếp hạng chặng");
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<nav class="mb-5 text-sm font-medium text-slate-500" aria-label="Điều hướng">
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChinhBTC.jsp">Trang chủ</a>
    <span class="mx-2 text-slate-300">/</span>
    <span class="text-slate-700">BXH chặng</span>
</nav>

<section class="mb-8 border-b border-slate-200 pb-6">
    <p class="page-kicker">Chức năng 3 · <%= HtmlUtil.escape(changDua.getTenChangDua()) %></p>
    <h1 class="mt-1 text-3xl font-extrabold tracking-tight text-slate-900">Bảng xếp hạng chặng</h1>
    <p class="mt-2 text-slate-500">Kết quả đầy đủ của các tay đua tham gia chặng <span class="font-semibold"><%= HtmlUtil.escape(changDua.getTenChangDua()) %></span>.</p>
</section>

<% if (loi != null) { %>
    <div class="mb-6 rounded-lg border border-red-300 bg-red-50 px-4 py-3 text-sm text-red-800"><%= HtmlUtil.escape(loi) %></div>
<% } %>

<section class="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
    <div class="border-b border-slate-200 px-5 py-5 sm:px-6">
        <h2 class="text-lg font-bold text-slate-900">BXH <%= HtmlUtil.escape(changDua.getTenChangDua()) %></h2>
        <p class="mt-1 text-sm text-slate-500">Tay đua bỏ cuộc không có thứ hạng về đích và được đặt cuối bảng.</p>
    </div>
    <div class="p-5 sm:p-6">
        <div class="overflow-x-auto rounded-lg border border-slate-200">
            <table class="w-full table-f1 border-collapse">
                <thead>
                    <tr>
                        <th class="text-center">Thứ hạng về đích</th>
                        <th class="text-center">Số hiệu tay đua</th>
                        <th>Họ tên tay đua</th>
                        <th>Đội đua</th>
                        <th class="text-right">Số vòng hoàn thành</th>
                        <th class="text-right">Thời gian hoàn thành (giây)</th>
                        <th class="text-center">Trạng thái</th>
                        <th class="text-right">Điểm chặng</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (changDua.getTayDuaDangKi().isEmpty()) { %>
                        <tr><td colspan="8" class="px-4 py-12 text-center text-slate-500">Chưa có kết quả tại chặng này.</td></tr>
                    <% } else { for (TayDuaDangKi dangKi : changDua.getTayDuaDangKi()) { %>
                        <tr>
                            <td class="text-center font-bold"><%= dangKi.getThuHangVeDich() == null ? "-" : dangKi.getThuHangVeDich() %></td>
                            <td class="text-center font-bold text-red-600"><%= HtmlUtil.escape(dangKi.getTayDuaDoiDua().getTayDua().getSoHieuTayDua()) %></td>
                            <td class="font-semibold text-slate-900"><%= HtmlUtil.escape(dangKi.getTayDuaDoiDua().getTayDua().getHoTen()) %></td>
                            <td><%= HtmlUtil.escape(dangKi.getTayDuaDoiDua().getDoiDua().getTenDoiDua()) %></td>
                            <td class="text-right"><%= dangKi.getSoVongHoanThanh() == null ? "-" : dangKi.getSoVongHoanThanh() %></td>
                            <td class="text-right font-mono"><%= dangKi.getThoiGianHoanThanh() == null ? "-" : dangKi.getThoiGianHoanThanh() %></td>
                            <td class="text-center">
                                <% if ("Hoàn thành".equals(dangKi.getTrangThai())) { %>
                                    <span class="rounded-full bg-emerald-100 px-2.5 py-1 text-xs font-bold text-emerald-700">Hoàn thành</span>
                                <% } else { %>
                                    <span class="rounded-full bg-amber-100 px-2.5 py-1 text-xs font-bold text-amber-700"><%= HtmlUtil.escape(dangKi.getTrangThai()) %></span>
                                <% } %>
                            </td>
                            <td class="text-right font-bold text-red-600"><%= dangKi.getDiemChang() == null ? "0" : dangKi.getDiemChang() %></td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
        <div class="mt-5 border-t border-slate-200 pt-5">
            <a href="<%= ctx %>/gdKQChangDua.jsp?tayDuaId=<%= ((f1.model.ThongKeKetQua) session.getAttribute("tayDuaM3")).getId() %>" class="text-sm font-semibold text-slate-600 hover:text-slate-900">← Quay lại kết quả theo chặng</a>
        </div>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
