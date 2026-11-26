<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, f1.dao.ThongKeKetQuaDAO, f1.model.ChangDua, f1.model.ThongKeKetQua, f1.util.DateUtil, f1.util.HtmlUtil" %>
<%@ include file="/WEB-INF/jspf/auth.jspf" %>
<%
    ArrayList<ChangDua> dsChangDua = (ArrayList<ChangDua>) session.getAttribute("dsChangDuaM3");
    ChangDua changDua = null;
    String loi = null;

    try {
        int changDuaId = Integer.parseInt(request.getParameter("changDuaId"));
        if (dsChangDua != null) {
            for (ChangDua item : dsChangDua) {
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
        session.setAttribute("module3Error", loi == null ? "Hãy chọn chặng đua trước." : loi);
        response.sendRedirect(request.getContextPath() + "/gdChonMuaGiai.jsp");
        return;
    }

    ArrayList<ThongKeKetQua> danhSach = new ArrayList<ThongKeKetQua>();
    try {
        danhSach = new ThongKeKetQuaDAO().layBXHTichLuy(changDua);
        session.setAttribute("changDuaMocM3", changDua);
        session.setAttribute("bxhTichLuyM3", danhSach);
    } catch (Exception e) {
        e.printStackTrace();
        loi = "Không tải được bảng xếp hạng tích lũy. Vui lòng kiểm tra dữ liệu kết quả chặng đua.";
    }

    request.setAttribute("pageTitle", "Bảng xếp hạng tay đua tích lũy");
%>
<%@ include file="/WEB-INF/jspf/header.jspf" %>

<nav class="mb-5 text-sm font-medium text-slate-500" aria-label="Điều hướng">
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChinhBTC.jsp">Trang chủ</a>
    <span class="mx-2 text-slate-300">/</span>
    <a class="text-red-600 hover:text-red-700" href="<%= ctx %>/gdChonMuaGiai.jsp">Mùa giải</a>
    <span class="mx-2 text-slate-300">/</span>
    <span class="text-slate-700">BXH tích lũy</span>
</nav>

<section class="mb-8 border-b border-slate-200 pb-6">
    <p class="page-kicker">Chức năng 3 · Mốc <%= HtmlUtil.escape(changDua.getTenChangDua()) %></p>
    <h1 class="mt-1 text-3xl font-extrabold tracking-tight text-slate-900">Bảng xếp hạng tay đua tích lũy</h1>
    <p class="mt-2 text-slate-500">Tổng hợp kết quả từ chặng đầu mùa đến <span class="font-semibold"><%= HtmlUtil.escape(changDua.getTenChangDua()) %></span> ngày <%= DateUtil.format(changDua.getThoiGianToChuc()) %>. Nhấn đúp tay đua để xem kết quả từng chặng.</p>
</section>

<% if (loi != null) { %>
    <div class="mb-6 rounded-lg border border-red-300 bg-red-50 px-4 py-3 text-sm text-red-800"><%= HtmlUtil.escape(loi) %></div>
<% } %>

<section class="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
    <div class="border-b border-slate-200 px-5 py-5 sm:px-6">
        <h2 class="text-lg font-bold text-slate-900">BXH tích lũy</h2>
        <p class="mt-1 text-sm text-slate-500">Xếp theo tổng điểm; nếu bằng điểm thì tổng thời gian hoàn thành thấp hơn xếp trên.</p>
    </div>
    <div class="p-5 sm:p-6">
        <div class="overflow-x-auto rounded-lg border border-slate-200">
            <table class="w-full table-f1 border-collapse">
                <thead>
                    <tr>
                        <th class="w-16 text-center">Thứ hạng</th>
                        <th>Họ tên</th>
                        <th>Ngày sinh</th>
                        <th>Quốc tịch</th>
                        <th>Số hiệu tay đua</th>
                        <th class="text-right">Tổng điểm</th>
                        <th class="text-right">Tổng thời gian (giây)</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (danhSach.isEmpty()) { %>
                        <tr><td colspan="7" class="px-4 py-12 text-center text-slate-500">Chưa có dữ liệu kết quả cho các chặng đến mốc đã chọn.</td></tr>
                    <% } else { for (ThongKeKetQua thongKe : danhSach) { %>
                        <tr class="cursor-pointer" title="Nhấn đúp để xem kết quả theo chặng"
                            ondblclick="window.location.href='<%= ctx %>/gdKQChangDua.jsp?tayDuaId=<%= thongKe.getId() %>'">
                            <td class="text-center font-bold"><%= thongKe.getThuHangTong() %></td>
                            <td class="font-semibold text-slate-900"><%= HtmlUtil.escape(thongKe.getHoTen()) %></td>
                            <td><%= DateUtil.format(thongKe.getNgaySinh()) %></td>
                            <td><%= HtmlUtil.escape(thongKe.getQuocTich()) %></td>
                            <td class="font-bold text-red-600"><%= HtmlUtil.escape(thongKe.getSoHieuTayDua()) %></td>
                            <td class="text-right font-bold text-red-600"><%= thongKe.getTongDiem() %></td>
                            <td class="text-right font-mono"><%= thongKe.getTongTGian() %></td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
        <div class="mt-5 border-t border-slate-200 pt-5">
            <a href="<%= ctx %>/gdChonChangDua.jsp?muaGiaiId=<%= changDua.getMuaGiai().getId() %>" class="text-sm font-semibold text-slate-600 hover:text-slate-900">← Chọn chặng đua khác</a>
        </div>
    </div>
</section>

<%@ include file="/WEB-INF/jspf/footer.jspf" %>
