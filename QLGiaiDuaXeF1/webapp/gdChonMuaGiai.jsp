<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, f1.dao.MuaGiaiDAO, f1.model.MuaGiai, f1.util.DateUtil, f1.util.HtmlUtil" %>
<%@ include file="/WEB-INF/jspf/auth.jspf" %>
<%
    ArrayList<MuaGiai> danhSach = new ArrayList<MuaGiai>();
    String loi = null;

    try {
        danhSach = new MuaGiaiDAO().layDSMuaGiai();
        session.setAttribute("dsMuaGiaiM3", danhSach);
    } catch (Exception e) {
        e.printStackTrace();
        loi = "Không tải được danh sách mùa giải. Vui lòng kiểm tra kết nối cơ sở dữ liệu.";
    }

    request.setAttribute("pageTitle", "Chọn mùa giải xem bảng xếp hạng");
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<nav class="mb-5 text-sm font-medium text-slate-500" aria-label="Điều hướng">
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChinhBTC.jsp">Trang chủ</a>
    <span class="mx-2 text-slate-300">/</span>
    <span class="text-slate-700">Xem bảng xếp hạng tay đua</span>
</nav>

<section class="mb-8 border-b border-slate-200 pb-6">
    <p class="page-kicker">Chức năng 3</p>
    <h1 class="mt-1 text-3xl font-extrabold tracking-tight text-slate-900">Chọn mùa giải</h1>
    <p class="mt-2 text-slate-500">Nhấn đúp vào mùa giải để chọn chặng đua mốc tính bảng xếp hạng.</p>
</section>

<% if (loi != null) { %>
    <div class="mb-6 rounded-lg border border-red-300 bg-red-50 px-4 py-3 text-sm text-red-800"><%= HtmlUtil.escape(loi) %></div>
<% } %>

<section class="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
    <div class="border-b border-slate-200 px-5 py-5 sm:px-6">
        <h2 class="text-lg font-bold text-slate-900">Danh sách mùa giải</h2>
        <p class="mt-1 text-sm text-slate-500">Bảng xếp hạng được tính trong phạm vi một mùa giải.</p>
    </div>
    <div class="p-5 sm:p-6">
        <div class="overflow-x-auto rounded-lg border border-slate-200">
            <table class="w-full table-f1 border-collapse">
                <thead>
                    <tr>
                        <th class="w-16">TT</th>
                        <th>Tên mùa giải</th>
                        <th>Năm tổ chức</th>
                        <th>Ngày bắt đầu</th>
                        <th>Ngày kết thúc</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (danhSach.isEmpty()) { %>
                        <tr><td colspan="5" class="px-4 py-12 text-center text-slate-500">Chưa có mùa giải trong hệ thống.</td></tr>
                    <% } else { int stt = 1; for (MuaGiai muaGiai : danhSach) { %>
                        <tr class="cursor-pointer" title="Nhấn đúp để chọn mùa giải"
                            ondblclick="window.location.href='<%= ctx %>/gdChonChangDua.jsp?muaGiaiId=<%= muaGiai.getId() %>'">
                            <td><%= stt++ %></td>
                            <td class="font-semibold text-slate-900"><%= HtmlUtil.escape(muaGiai.getTenMuaGiai()) %></td>
                            <td><%= muaGiai.getNamToChuc() %></td>
                            <td><%= DateUtil.format(muaGiai.getNgayBatDau()) %></td>
                            <td><%= DateUtil.format(muaGiai.getNgayKetThuc()) %></td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
        <div class="mt-5 border-t border-slate-200 pt-5">
            <a href="<%= ctx %>/gdChinhBTC.jsp" class="text-sm font-semibold text-slate-600 hover:text-slate-900">← Quay lại trang chủ</a>
        </div>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
