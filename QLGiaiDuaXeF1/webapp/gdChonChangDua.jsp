<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.time.LocalDate, java.util.ArrayList, f1.dao.ChangDuaDAO, f1.model.ChangDua, f1.model.MuaGiai, f1.util.DateUtil, f1.util.HtmlUtil" %>
<%@ include file="/WEB-INF/jspf/auth.jspf" %>
<%
    ArrayList<MuaGiai> dsMuaGiai = (ArrayList<MuaGiai>) session.getAttribute("dsMuaGiaiM3");
    MuaGiai muaGiai = null;
    String loi = null;

    try {
        int muaGiaiId = Integer.parseInt(request.getParameter("muaGiaiId"));
        if (dsMuaGiai != null) {
            for (MuaGiai item : dsMuaGiai) {
                if (item.getId() == muaGiaiId) {
                    muaGiai = item;
                    break;
                }
            }
        }
    } catch (Exception e) {
        loi = "Mùa giải được chọn không hợp lệ.";
    }

    if (muaGiai == null) {
        session.setAttribute("module3Error", loi == null ? "Hãy chọn mùa giải trước." : loi);
        response.sendRedirect(request.getContextPath() + "/gdChonMuaGiai.jsp");
        return;
    }

    ArrayList<ChangDua> danhSach = new ArrayList<ChangDua>();
    try {
        danhSach = new ChangDuaDAO().layDSChangDua(muaGiai);
        session.setAttribute("muaGiaiM3", muaGiai);
        session.setAttribute("dsChangDuaM3", danhSach);
    } catch (Exception e) {
        e.printStackTrace();
        loi = "Không tải được danh sách chặng đua. Vui lòng kiểm tra kết nối cơ sở dữ liệu.";
    }

    String loiSession = (String) session.getAttribute("module3Error");
    session.removeAttribute("module3Error");
    if (loiSession != null) {
        loi = loiSession;
    }
    request.setAttribute("pageTitle", "Chọn chặng đua xem bảng xếp hạng");
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<nav class="mb-5 text-sm font-medium text-slate-500" aria-label="Điều hướng">
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChinhBTC.jsp">Trang chủ</a>
    <span class="mx-2 text-slate-300">/</span>
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChonMuaGiai.jsp">Mùa giải</a>
    <span class="mx-2 text-slate-300">/</span>
    <span class="text-slate-700">Chọn chặng đua</span>
</nav>

<section class="mb-8 border-b border-slate-200 pb-6">
    <p class="page-kicker">Chức năng 3 · <%= HtmlUtil.escape(muaGiai.getTenMuaGiai()) %></p>
    <h1 class="mt-1 text-3xl font-extrabold tracking-tight text-slate-900">Chọn chặng đua mốc</h1>
    <p class="mt-2 text-slate-500">Nhấn đúp chặng đã kết thúc để xem BXH tích lũy từ chặng đầu mùa đến chặng đó.</p>
</section>

<% if (loi != null) { %>
    <div class="mb-6 rounded-lg border border-red-300 bg-red-50 px-4 py-3 text-sm text-red-800"><%= HtmlUtil.escape(loi) %></div>
<% } %>

<section class="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
    <div class="border-b border-slate-200 px-5 py-5 sm:px-6">
        <h2 class="text-lg font-bold text-slate-900">Danh sách chặng đua</h2>
        <p class="mt-1 text-sm text-slate-500">Mùa giải đang chọn: <span class="font-semibold"><%= HtmlUtil.escape(muaGiai.getTenMuaGiai()) %></span>.</p>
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
                        <th>Trạng thái</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (danhSach.isEmpty()) { %>
                        <tr><td colspan="7" class="px-4 py-12 text-center text-slate-500">Chưa có chặng đua trong mùa giải.</td></tr>
                    <% } else { int stt = 1; LocalDate homNay = LocalDate.now(); for (ChangDua changDua : danhSach) {
                        boolean daKetThuc = changDua.getThoiGianToChuc().isBefore(homNay);
                        boolean dangDienRa = changDua.getThoiGianToChuc().isEqual(homNay);
                        String trangThai = daKetThuc ? "Đã kết thúc" : (dangDienRa ? "Đang diễn ra" : "Chưa diễn ra");
                    %>
                        <tr class="<%= daKetThuc ? "cursor-pointer" : "cursor-not-allowed opacity-70" %>" title="<%= daKetThuc ? "Nhấn đúp để xem bảng xếp hạng" : "Chặng chưa có bảng xếp hạng" %>"
                            <% if (daKetThuc) { %>ondblclick="window.location.href='<%= ctx %>/gdBXHTichLuy.jsp?changDuaId=<%= changDua.getId() %>'"<% } %>>
                            <td><%= stt++ %></td>
                            <td class="font-mono font-semibold">C<%= changDua.getId() %></td>
                            <td class="font-semibold text-slate-900"><%= HtmlUtil.escape(changDua.getTenChangDua()) %></td>
                            <td><%= changDua.getSoVongDua() %></td>
                            <td><%= HtmlUtil.escape(changDua.getDiaDiem()) %></td>
                            <td><%= DateUtil.format(changDua.getThoiGianToChuc()) %></td>
                            <td>
                                <% if (daKetThuc) { %>
                                    <span class="rounded-full bg-emerald-100 px-2.5 py-1 text-xs font-bold text-emerald-700">Đã kết thúc</span>
                                <% } else if (dangDienRa) { %>
                                    <span class="rounded-full bg-amber-100 px-2.5 py-1 text-xs font-bold text-amber-700">Đang diễn ra</span>
                                <% } else { %>
                                    <span class="rounded-full bg-slate-200 px-2.5 py-1 text-xs font-bold text-slate-600">Chưa diễn ra</span>
                                <% } %>
                            </td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
        <div class="mt-5 border-t border-slate-200 pt-5">
            <a href="<%= ctx %>/gdChonMuaGiai.jsp" class="text-sm font-semibold text-slate-600 hover:text-slate-900">← Chọn mùa giải khác</a>
        </div>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
