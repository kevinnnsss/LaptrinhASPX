<%@ Page Title="Thống Kê & Báo Cáo Chi Tiết" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Statistics.aspx.cs" Inherits="BCBTL.Admin.Statistics" %>

<asp:Content ID="Content1" ContentPlaceHolderID="headAdmin" runat="server">
    <style>
        .stats-filter-panel {
            background: linear-gradient(125deg, #0B0E14 0%, #151C28 100%);
            border: 1px solid rgba(198, 161, 91, 0.34);
            border-radius: var(--radius-md);
            padding: 18px 22px;
            margin-bottom: 22px;
            color: #F5F2EB;
            display: flex;
            align-items: flex-end;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 14px;
            box-shadow: var(--shadow-sm);
        }
        .stats-filter-fields { display: flex; align-items: flex-end; gap: 12px; flex-wrap: wrap; }
        .stats-filter-group label {
            display: block; font-size: 10.5px; font-weight: 800; text-transform: uppercase;
            letter-spacing: 0.12em; color: var(--gold-light); margin-bottom: 5px;
        }
        .stats-filter-group .form-control {
            height: 38px; background: rgba(255,255,255,0.08); border-color: rgba(198, 161, 91, 0.3);
            color: #FFFFFF; min-width: 155px;
        }
        .stats-filter-group select.form-control option { color: #161513; background: #FFFFFF; }
        .stats-filter-group input[type="date"]::-webkit-calendar-picker-indicator { filter: invert(1); cursor: pointer; }
        .stats-period-note { font-size: 12px; color: var(--text-muted); margin-bottom: 16px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; }
        .rank-badge {
            width: 26px; height: 26px; border-radius: 8px; display: inline-flex; align-items: center; justify-content: center;
            font-weight: 800; font-size: 12px; background: var(--bg-pedestal); color: var(--obsidian);
        }
        .rank-1 { background: linear-gradient(135deg, #E8CE93, #B8903D); color: #0B0E14; }
        .rank-2 { background: #E2E8F0; color: #1E293B; }
        .rank-3 { background: #FDE6D2; color: #9A3412; }
        .segment-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 16px; }
        .segment-box {
            padding: 13px 15px; border-radius: 11px; border: 1px solid var(--border-color); background: var(--bg-subtle);
        }
        .segment-box small { display: block; font-size: 11px; color: var(--text-muted); font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; }
        .segment-box strong { display: block; font-family: var(--font-serif); font-size: 24px; color: var(--obsidian); line-height: 1.15; margin-top: 3px; }
        .segment-box span { font-size: 11.5px; color: var(--gold-dark); font-weight: 700; }

        /* 3D Luxury Pyramid Chart Controls & Theme */
        .pyramid-panel { transition: background 0.2s ease, border-color 0.2s ease, color 0.2s ease; }
        .pyramid-panel.is-dark {
            background: #12161F !important;
            border-color: #263042 !important;
            color: #F8FAFC !important;
        }
        .pyramid-panel.is-dark .panel-header { border-bottom-color: rgba(255,255,255,0.09) !important; }
        .pyramid-panel.is-dark .panel-title-wrap h3 { color: #F8FAFC !important; }
        .pyramid-panel.is-dark .panel-sub { color: #94A3B8 !important; }
        .pyramid-panel.is-dark .pyramid-summary-bar {
            background: #0E1219;
            border-bottom-color: rgba(255,255,255,0.08);
            color: #CBD5E1;
        }
        .pyramid-panel.is-dark .pyramid-summary-bar strong { color: #F8FAFC; }
        .pyramid-panel.is-dark .pyramid-summary-bar .gold-val { color: #F0D281; }
        .pyramid-controls {
            display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
        }
        .pyramid-seg-group {
            display: inline-flex; align-items: center; gap: 2px;
            background: #F4EFE4; border: 1px solid #E3D9C3; border-radius: 9px; padding: 2px;
        }
        .pyramid-panel.is-dark .pyramid-seg-group {
            background: #1C2230; border-color: rgba(255,255,255,0.12);
        }
        .pyramid-seg-btn {
            border: none; background: transparent; color: #5B6472;
            font-size: 11px; font-weight: 700; padding: 5px 10px; border-radius: 7px;
            cursor: pointer; transition: all 0.16s ease; white-space: nowrap;
        }
        .pyramid-panel.is-dark .pyramid-seg-btn { color: #94A3B8; }
        .pyramid-seg-btn.active {
            background: #14171D; color: #EED082;
        }
        .pyramid-panel.is-dark .pyramid-seg-btn.active {
            background: linear-gradient(135deg, #F0D281, #C69B3B); color: #12161F;
        }
        .pyramid-summary-bar {
            display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap;
            gap: 10px; padding: 9px 20px; background: #FCFBF8;
            border-bottom: 1px solid #F1ECE1; font-size: 12px; color: #5B6472;
            font-variant-numeric: tabular-nums;
        }
        .pyramid-summary-bar strong { color: #181B22; }
        .pyramid-summary-bar .gold-val { color: #B4882E; font-weight: 800; }
        .pyramid-stage-wrap {
            position: relative; width: 100%; padding: 8px 12px 12px;
        }
        #statsPyramidCanvas {
            display: block; width: 100%; height: 360px; cursor: pointer;
        }
        .pyramid-tooltip {
            position: absolute; z-index: 25; pointer-events: none;
            min-width: 215px; border-radius: 12px; padding: 10px 13px;
            font-size: 12px; line-height: 1.5; border: 1px solid #DFD6C0;
            background: rgba(255,255,255,0.97); color: #14171D;
            box-shadow: 0 12px 28px rgba(15, 23, 42, 0.18);
            backdrop-filter: blur(8px); display: none;
            font-variant-numeric: tabular-nums;
        }
        .pyramid-panel.is-dark .pyramid-tooltip {
            background: rgba(15, 20, 30, 0.96); border-color: #334155; color: #F8FAFC;
        }
        .pyramid-tip-head {
            display: flex; align-items: center; justify-content: space-between; gap: 10px;
            padding-bottom: 6px; margin-bottom: 6px; border-bottom: 1px solid rgba(198,161,91,0.28);
            font-weight: 800;
        }
        .pyramid-tip-row {
            display: flex; justify-content: space-between; gap: 12px;
        }
        .pyramid-tip-row span { opacity: 0.72; }
        .pyramid-tip-row strong.gold { color: #C59A38; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="AdminMainContent" runat="server">
    <!-- BỘ LỌC THỜI GIAN & XUẤT BÁO CÁO -->
    <div class="stats-filter-panel no-print">
        <div class="stats-filter-fields">
            <div class="stats-filter-group">
                <label>Khoảng Thời Gian</label>
                <asp:DropDownList ID="ddlRangePreset" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlRangePreset_SelectedIndexChanged">
                    <asp:ListItem Value="ALL" Selected="True">Tất cả thời gian</asp:ListItem>
                    <asp:ListItem Value="7D">7 ngày gần nhất</asp:ListItem>
                    <asp:ListItem Value="30D">30 ngày gần nhất</asp:ListItem>
                    <asp:ListItem Value="6M">6 tháng gần nhất</asp:ListItem>
                    <asp:ListItem Value="YEAR">Trong năm nay</asp:ListItem>
                    <asp:ListItem Value="CUSTOM">Tùy chọn ngày...</asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="stats-filter-group">
                <label>Lọc Theo Tháng</label>
                <select id="ddlQuickMonth" class="form-control" onchange="applyQuickMonthFilter(this.value)">
                    <option value="">Tất cả các tháng</option>
                </select>
            </div>

            <div class="stats-filter-group">
                <label>Từ Ngày</label>
                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
            </div>

            <div class="stats-filter-group">
                <label>Đến Ngày</label>
                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
            </div>

            <asp:Button ID="btnApplyFilter" runat="server" Text="Lọc Thống Kê" CssClass="btn btn-gold" OnClick="btnApplyFilter_Click" />
        </div>

        <div style="display:flex;gap:10px;flex-wrap:wrap;">
            <asp:Button ID="btnExportCsv" runat="server" Text="⬇ Xuất Báo Cáo Excel (.xlsx)" CssClass="btn btn-glass" OnClick="btnExportCsv_Click" />
            <button type="button" class="btn btn-glass" onclick="window.print()">🖨 In / Xuất PDF</button>
        </div>
    </div>

    <div class="stats-period-note">
        <span>Phạm vi báo cáo: <strong><asp:Literal ID="litPeriodSummary" runat="server">Toàn bộ dữ liệu hệ thống</asp:Literal></strong></span>
        <span>Cập nhật lúc: <strong><asp:Literal ID="litGeneratedAt" runat="server"></asp:Literal></strong></span>
    </div>

    <!-- 6 THẺ KPI CHI TIẾT -->
    <div class="kpi-grid-3">
        <div class="kpi-card" style="--kpi-accent:#137A40; --kpi-bg:#ECFBF2;">
            <div class="kpi-head">
                <span class="kpi-label">Doanh Thu Hợp Lệ</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="2" x2="12" y2="22"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litValidRevenue" runat="server">0 ₫</asp:Literal></div>
            </div>
            <div class="kpi-foot">
                <span>Đã hoàn tất: <strong><asp:Literal ID="litCompletedRevenue" runat="server">0 ₫</asp:Literal></strong></span>
                <span class="kpi-trend trend-up"><asp:Literal ID="litCompletionRate" runat="server">0%</asp:Literal> hoàn tất</span>
            </div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#1D4ED8; --kpi-bg:#EFF6FF;">
            <div class="kpi-head">
                <span class="kpi-label">Tổng Số Đơn Hàng</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litTotalOrders" runat="server">0</asp:Literal></div>
            </div>
            <div class="kpi-foot">
                <span><asp:Literal ID="litOrderBreakdown" runat="server">0 hoàn tất • 0 chờ</asp:Literal></span>
                <span class="kpi-trend trend-gold"><asp:Literal ID="litActiveOrders" runat="server">0</asp:Literal> hợp lệ</span>
            </div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#B8903D; --kpi-bg:#FAF3E3;">
            <div class="kpi-head">
                <span class="kpi-label">Giá Trị Đơn Trung Bình (AOV)</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2v20M2 12h20"/><circle cx="12" cy="12" r="9"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litAvgOrderValue" runat="server">0 ₫</asp:Literal></div>
            </div>
            <div class="kpi-foot">
                <span>Trung bình mỗi đơn hợp lệ</span>
                <span class="kpi-trend trend-gold">Haute Horlogerie</span>
            </div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#6D28D9; --kpi-bg:#F5F3FF;">
            <div class="kpi-head">
                <span class="kpi-label">Tổng Đồng Hồ Đã Bán</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="6"/><polyline points="12 10 12 12 13.5 13.5"/><path d="M9.5 6.5 10 3h4l.5 3.5M9.5 17.5 10 21h4l.5-3.5"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litTotalWatchesSold" runat="server">0</asp:Literal></div>
            </div>
            <div class="kpi-foot">
                <span>Tổng sản phẩm khách đã đặt</span>
                <span class="kpi-trend trend-up"><asp:Literal ID="litUniqueCustomers" runat="server">0</asp:Literal> khách hàng</span>
            </div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#0B0E14; --kpi-bg:#EFEAE0;">
            <div class="kpi-head">
                <span class="kpi-label">Tổng Giá Trị Tồn Kho</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2 2 7l10 5 10-5-10-5Z"/><path d="m2 17 10 5 10-5"/><path d="m2 12 10 5 10-5"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litInventoryValue" runat="server">0 ₫</asp:Literal></div>
            </div>
            <div class="kpi-foot">
                <span>Tổng tồn: <strong><asp:Literal ID="litTotalStockUnits" runat="server">0</asp:Literal> chiếc</strong></span>
                <span class="kpi-trend trend-gold"><asp:Literal ID="litTotalModels" runat="server">0</asp:Literal> mẫu</span>
            </div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#8F1D24; --kpi-bg:#FDF2F2;">
            <div class="kpi-head">
                <span class="kpi-label">Cảnh Báo Kho &amp; Tỷ Lệ Hủy</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litLowStockCount" runat="server">0</asp:Literal> mẫu</div>
            </div>
            <div class="kpi-foot">
                <span>Sắp hết hàng (≤ 5 chiếc)</span>
                <span class="kpi-trend trend-red">Hủy: <asp:Literal ID="litCancelRate" runat="server">0%</asp:Literal></span>
            </div>
        </div>
    </div>

    <!-- BIỂU ĐỒ DOANH THU + DONUT TRẠNG THÁI ĐƠN HÀNG -->
    <div class="analytics-grid">
        <div class="panel pyramid-panel" id="statsPyramidPanel" style="margin-bottom:0;">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Biểu Đồ Hình Tháp 3D Doanh Thu &amp; Đơn Hàng</h3></div>
                    <div class="panel-sub">Sắp xếp từ thấp đến cao • Rê chuột vào từng khối 3D để xem doanh số, số đơn &amp; tỷ trọng</div>
                </div>
                <div class="pyramid-controls no-print">
                    <span class="order-id-pill"><asp:Literal ID="litChartGranularity" runat="server">Theo tháng</asp:Literal></span>
                    <div class="pyramid-seg-group" role="group" aria-label="Kiểu biểu đồ tháp">
                        <button type="button" id="btnPyrTower" class="pyramid-seg-btn active" onclick="StatsPyramid.setStyle('tower')">Tháp 3D Bậc Thang</button>
                        <button type="button" id="btnPyrStacked" class="pyramid-seg-btn" onclick="StatsPyramid.setStyle('stacked')">Kim Tự Tháp 3D</button>
                    </div>
                    <div class="pyramid-seg-group" role="group" aria-label="Giao diện biểu đồ">
                        <button type="button" id="btnPyrLight" class="pyramid-seg-btn active" onclick="StatsPyramid.setTheme('light')">Sáng</button>
                        <button type="button" id="btnPyrDark" class="pyramid-seg-btn" onclick="StatsPyramid.setTheme('dark')">Tối</button>
                    </div>
                </div>
            </div>
            <div class="pyramid-summary-bar" id="statsPyramidSummary">
                <div>
                    Thấp nhất: <strong id="pyrMinVal">—</strong> &nbsp;→&nbsp;
                    Đỉnh tháp ★: <strong id="pyrMaxVal" class="gold-val">—</strong>
                </div>
                <div>
                    Tổng kỳ: <strong id="pyrSumRev" class="gold-val">0 ₫</strong> &nbsp;•&nbsp;
                    <strong id="pyrSumOrd">0 đơn</strong>
                </div>
            </div>
            <div class="panel-body" style="padding:0;">
                <div class="pyramid-stage-wrap" id="statsRevenueWrap">
                    <div class="pyramid-tooltip" id="statsRevenueTooltip"></div>
                    <canvas id="statsPyramidCanvas" height="360"></canvas>
                </div>
            </div>
        </div>

        <div class="panel" style="margin-bottom:0;">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Cơ Cấu Trạng Thái Đơn Hàng</h3></div>
                    <div class="panel-sub">Tỷ lệ phân bổ theo quy trình xử lý đơn</div>
                </div>
            </div>
            <div class="panel-body">
                <div class="donut-layout">
                    <div class="donut-wrap">
                        <svg id="orderStatusDonutSvg" viewBox="0 0 160 160" width="168" height="168" style="transform: rotate(-90deg);"></svg>
                        <div class="donut-center">
                            <strong id="orderDonutTotal"><asp:Literal ID="litDonutTotalOrders" runat="server">0</asp:Literal></strong>
                            <small>Đơn Hàng</small>
                        </div>
                    </div>
                    <div class="donut-legend" id="orderStatusLegend"></div>
                </div>
            </div>
        </div>
    </div>

    <!-- PHÂN TÍCH THƯƠNG HIỆU + PHÂN KHÚC GIÁ & GIỚI TÍNH -->
    <div class="stats-two-col">
        <div class="panel" style="margin-bottom:0;">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Thống Kê Theo Thương Hiệu</h3></div>
                    <div class="panel-sub">So sánh số mẫu, tồn kho và giá trị hàng hóa theo từng hãng</div>
                </div>
            </div>
            <div class="panel-body">
                <div class="metric-bars">
                    <asp:Repeater ID="rptBrandStats" runat="server">
                        <ItemTemplate>
                            <div class="metric-bar-item">
                                <div class="metric-bar-head">
                                    <strong><%# Eval("BrandName") %></strong>
                                    <span><%# string.Format("{0:N0} ₫", Eval("InventoryValue")) %></span>
                                </div>
                                <div class="metric-bar-track">
                                    <div class="metric-bar-fill" style='<%# "width:" + Eval("BarPercent") + "%;" %>'></div>
                                </div>
                                <div class="metric-bar-meta">
                                    <span><%# Eval("ProductCount") %> mẫu • Tồn kho: <%# Eval("TotalStock") %> chiếc</span>
                                    <span>Đã bán: <strong><%# Eval("SoldQty") %></strong> (<%# string.Format("{0:N0} ₫", Eval("SoldRevenue")) %>)</span>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

        <div class="panel" style="margin-bottom:0;">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Phân Khúc Giá &amp; Giới Tính</h3></div>
                    <div class="panel-sub">Cơ cấu sản phẩm đang mở bán trên KevLouis Atelier</div>
                </div>
            </div>
            <div class="panel-body">
                <div class="segment-grid">
                    <div class="segment-box">
                        <small>Đồng Hồ Nam</small>
                        <strong><asp:Literal ID="litMaleCount" runat="server">0</asp:Literal> mẫu</strong>
                        <span><asp:Literal ID="litMalePct" runat="server">0%</asp:Literal> bộ sưu tập</span>
                    </div>
                    <div class="segment-box">
                        <small>Đồng Hồ Nữ &amp; Unisex</small>
                        <strong><asp:Literal ID="litFemaleUnisexCount" runat="server">0</asp:Literal> mẫu</strong>
                        <span><asp:Literal ID="litFemaleUnisexPct" runat="server">0%</asp:Literal> bộ sưu tập</span>
                    </div>
                </div>

                <div class="metric-bars">
                    <asp:Repeater ID="rptPriceSegments" runat="server">
                        <ItemTemplate>
                            <div class="metric-bar-item">
                                <div class="metric-bar-head">
                                    <strong><%# Eval("Label") %></strong>
                                    <span><%# Eval("Count") %> mẫu (<%# Eval("Percent") %>%)</span>
                                </div>
                                <div class="metric-bar-track">
                                    <div class="metric-bar-fill" style='<%# "width:" + Eval("Percent") + "%;background:" + Eval("Color") + ";" %>'></div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>
    </div>

    <!-- TOP SẢN PHẨM BÁN CHẠY + TOP KHÁCH HÀNG -->
    <div class="stats-two-col">
        <div class="panel" style="margin-bottom:0;">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Top Đồng Hồ Bán Chạy Nhất</h3></div>
                    <div class="panel-sub">Xếp hạng theo số lượng bán ra &amp; doanh thu đóng góp</div>
                </div>
            </div>
            <div class="panel-body no-pad">
                <div class="table-responsive">
                    <asp:GridView ID="gvTopProducts" runat="server" AutoGenerateColumns="False" CssClass="admin-table" GridLines="None">
                        <Columns>
                            <asp:TemplateField HeaderText="#" ItemStyle-Width="48px">
                                <ItemTemplate>
                                    <span class='rank-badge <%# Container.DataItemIndex < 3 ? "rank-" + (Container.DataItemIndex + 1) : "" %>'><%# Container.DataItemIndex + 1 %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Sản Phẩm">
                                <ItemTemplate>
                                    <div class="product-cell">
                                        <span class="watch-photo-thumb">
                                            <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' alt="" />
                                        </span>
                                        <div>
                                            <strong><%# Eval("Title") %></strong>
                                            <small><%# Eval("BrandName") %> • Còn <%# Eval("StockQuantity") %> chiếc</small>
                                        </div>
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="TotalSold" HeaderText="Đã Bán" ItemStyle-CssClass="text-center nowrap" />
                            <asp:TemplateField HeaderText="Doanh Thu" ItemStyle-CssClass="text-right">
                                <ItemTemplate>
                                    <span class="price-cell"><%# string.Format("{0:N0} ₫", Eval("Revenue")) %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div style="padding:26px;text-align:center;color:var(--text-muted);">Chưa có dữ liệu bán hàng trong khoảng thời gian đã chọn.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <div class="panel" style="margin-bottom:0;">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Top Khách Hàng Thân Thiết</h3></div>
                    <div class="panel-sub">Khách hàng có tổng giá trị đơn hàng cao nhất</div>
                </div>
            </div>
            <div class="panel-body no-pad">
                <div class="table-responsive">
                    <asp:GridView ID="gvTopCustomers" runat="server" AutoGenerateColumns="False" CssClass="admin-table" GridLines="None">
                        <Columns>
                            <asp:TemplateField HeaderText="#" ItemStyle-Width="48px">
                                <ItemTemplate>
                                    <span class='rank-badge <%# Container.DataItemIndex < 3 ? "rank-" + (Container.DataItemIndex + 1) : "" %>'><%# Container.DataItemIndex + 1 %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Khách Hàng">
                                <ItemTemplate>
                                    <strong><%# Eval("CustomerName") %></strong>
                                    <div style="font-size:11.5px;color:var(--text-muted);"><%# Eval("CustomerPhone") %></div>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="OrderCount" HeaderText="Số Đơn" ItemStyle-CssClass="text-center nowrap" />
                            <asp:TemplateField HeaderText="Tổng Chi Tiêu" ItemStyle-CssClass="text-right">
                                <ItemTemplate>
                                    <span class="price-cell"><%# string.Format("{0:N0} ₫", Eval("TotalSpent")) %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div style="padding:26px;text-align:center;color:var(--text-muted);">Chưa có khách hàng đặt đơn trong khoảng thời gian này.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>

    <!-- BÁO CÁO SỨC KHỎE TỒN KHO CHI TIẾT -->
    <div class="panel" id="inventory">
        <div class="panel-header">
            <div>
                <div class="panel-title-wrap"><h3>Báo Cáo Tồn Kho Cần Nhập Thêm (≤ 5 Chiếc)</h3></div>
                <div class="panel-sub">Danh sách đồng hồ sắp hết hàng kèm giá trị hiện tại để chủ động nhập kho</div>
            </div>
            <a href="ManageProducts.aspx" class="btn btn-obsidian btn-sm no-print">Mở Quản Lý Kho →</a>
        </div>
        <div class="panel-body no-pad">
            <div class="table-responsive">
                <asp:GridView ID="gvInventoryAlert" runat="server" AutoGenerateColumns="False" CssClass="admin-table" GridLines="None">
                    <Columns>
                        <asp:TemplateField HeaderText="Sản Phẩm">
                            <ItemTemplate>
                                <div class="product-cell">
                                    <span class="watch-photo-thumb">
                                        <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' alt="" />
                                    </span>
                                    <div>
                                        <strong><%# Eval("Title") %></strong>
                                        <small><%# Eval("BrandName") %></small>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Đơn Giá" ItemStyle-CssClass="text-right">
                            <ItemTemplate><span class="price-cell"><%# string.Format("{0:N0} ₫", Eval("Price")) %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Mức Tồn Kho">
                            <ItemTemplate>
                                <span class="stock-pill stock-low"><%# Eval("StockQuantity") %> chiếc</span>
                                <div class="mini-stock-bar"><span style='<%# "width:" + Math.Min(100, Convert.ToInt32(Eval("StockQuantity")) * 20) + "%;" %>'></span></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-right no-print">
                            <ItemTemplate>
                                <a href="ManageProducts.aspx" class="btn btn-outline btn-sm">Nhập kho</a>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div style="padding:26px;text-align:center;color:var(--emerald);font-weight:700;">✔ Tất cả sản phẩm đều có mức tồn kho an toàn (> 5 chiếc).</div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>
    </div>

    <!-- JSON PAYLOADS FOR INTERACTIVE CHARTS -->
    <asp:HiddenField ID="hfRevenueSeriesJson" runat="server" Value="[]" />
    <asp:HiddenField ID="hfOrderStatusJson" runat="server" Value="[]" />

    <script>
        // Quick Month Filter helper (populates last 12 months & syncs with txtFromDate / txtToDate)
        (function () {
            var ddl = document.getElementById('ddlQuickMonth');
            var fromEl = document.getElementById('<%= txtFromDate.ClientID %>');
            var toEl = document.getElementById('<%= txtToDate.ClientID %>');
            if (!ddl) return;

            var now = new Date();
            for (var i = 0; i < 12; i++) {
                var d = new Date(now.getFullYear(), now.getMonth() - i, 1);
                var y = d.getFullYear();
                var m = d.getMonth() + 1;
                var val = y + '-' + (m < 10 ? '0' + m : m);
                var opt = document.createElement('option');
                opt.value = val;
                opt.textContent = 'Tháng ' + (m < 10 ? '0' + m : m) + '/' + y;
                ddl.appendChild(opt);
            }

            // Detect if current From/To matches a full calendar month
            if (fromEl && toEl && fromEl.value && toEl.value) {
                var f = fromEl.value, t = toEl.value;
                if (f.length === 10 && t.length === 10 && f.slice(0, 7) === t.slice(0, 7) && f.slice(8, 10) === '01') {
                    var ym = f.slice(0, 7);
                    var parts = ym.split('-');
                    var lastDay = new Date(parseInt(parts[0], 10), parseInt(parts[1], 10), 0).getDate();
                    if (parseInt(t.slice(8, 10), 10) === lastDay) {
                        ddl.value = ym;
                    }
                }
            }

            window.applyQuickMonthFilter = function (ym) {
                var rangeEl = document.getElementById('<%= ddlRangePreset.ClientID %>');
                var btnApply = document.getElementById('<%= btnApplyFilter.ClientID %>');
                if (!ym) {
                    if (fromEl) fromEl.value = '';
                    if (toEl) toEl.value = '';
                    if (rangeEl) rangeEl.value = 'ALL';
                } else {
                    var parts = ym.split('-');
                    var y = parseInt(parts[0], 10);
                    var m = parseInt(parts[1], 10);
                    var lastDay = new Date(y, m, 0).getDate();
                    if (fromEl) fromEl.value = ym + '-01';
                    if (toEl) toEl.value = ym + '-' + (lastDay < 10 ? '0' + lastDay : lastDay);
                    if (rangeEl) rangeEl.value = 'CUSTOM';
                }
                if (btnApply) btnApply.click();
            };
        })();

        (function () {
            // 1. Render 3D Metallic Gold Pyramid Chart (Ascending Low -> High)
            var revRaw = document.getElementById('<%= hfRevenueSeriesJson.ClientID %>').value;
            var revData = [];
            try { revData = JSON.parse(revRaw || '[]'); } catch (e) { revData = []; }

            var canvas = document.getElementById('statsPyramidCanvas');
            var tooltip = document.getElementById('statsRevenueTooltip');
            var panel = document.getElementById('statsPyramidPanel');

            if (canvas && canvas.getContext) {
                var ctx = canvas.getContext('2d');
                var sortedData = revData.slice().sort(function (a, b) { return (a.Revenue || 0) - (b.Revenue || 0); });
                var styleMode = 'tower';
                var themeMode = 'light';
                var hoverIdx = -1;
                var hitZones = [];
                var animStart = performance.now();
                var animProg = 0;

                var totalRev = sortedData.reduce(function (s, d) { return s + (d.Revenue || 0); }, 0);
                var totalOrd = sortedData.reduce(function (s, d) { return s + (d.OrderCount || 0); }, 0);

                function fmtShortVnd(v) {
                    if (v >= 1000000000) return (v / 1000000000).toFixed(2).replace('.', ',') + ' tỷ';
                    if (v >= 10000000) return Math.round(v / 1000000) + 'tr';
                    if (v >= 1000000) return (v / 1000000).toFixed(1).replace('.', ',') + 'tr';
                    return Math.round(v / 1000) + 'k';
                }
                function fmtFullVnd(v) {
                    return Math.round(v).toLocaleString('vi-VN') + ' ₫';
                }
                function easeOutCubic(x) { return 1 - Math.pow(1 - x, 3); }

                if (sortedData.length > 0) {
                    var lowD = sortedData[0], peakD = sortedData[sortedData.length - 1];
                    if (document.getElementById('pyrMinVal')) document.getElementById('pyrMinVal').textContent = lowD.Label + ' (' + fmtShortVnd(lowD.Revenue) + ')';
                    if (document.getElementById('pyrMaxVal')) document.getElementById('pyrMaxVal').textContent = peakD.Label + ' (' + fmtShortVnd(peakD.Revenue) + ')';
                    if (document.getElementById('pyrSumRev')) document.getElementById('pyrSumRev').textContent = fmtShortVnd(totalRev);
                    if (document.getElementById('pyrSumOrd')) document.getElementById('pyrSumOrd').textContent = totalOrd + ' đơn';
                }

                var palettes = {
                    light: {
                        bgTop: '#FFFFFF', bgBot: '#FBF8F1', floor: 'rgba(184,141,50,0.08)',
                        grid: 'rgba(180,155,105,0.16)', axis: '#64748B', text: '#14171D',
                        subText: '#6B7280', shadow: 'rgba(60,44,15,0.18)'
                    },
                    dark: {
                        bgTop: '#131823', bgBot: '#0B0F17', floor: 'rgba(229,193,105,0.06)',
                        grid: 'rgba(255,255,255,0.07)', axis: '#94A3B8', text: '#F8FAFC',
                        subText: '#94A3B8', shadow: 'rgba(0,0,0,0.55)'
                    }
                };

                function goldFaces(i, n, isH, isPeak) {
                    var k = n > 1 ? i / (n - 1) : 1;
                    var hue = 41 - k * 4;
                    var sat = 52 + k * 28;
                    var baseL = 68 - k * 14 + (isH ? 6 : 0);
                    return {
                        frontTop: 'hsl(' + (hue + 4) + ',' + (sat + 8) + '%,' + Math.min(92, baseL + 18) + '%)',
                        frontMid: 'hsl(' + hue + ',' + sat + '%,' + baseL + '%)',
                        frontBot: 'hsl(' + (hue - 4) + ',' + (sat + 6) + '%,' + Math.max(28, baseL - 16) + '%)',
                        sideTop:  'hsl(' + (hue - 3) + ',' + (sat + 4) + '%,' + Math.max(24, baseL - 10) + '%)',
                        sideBot:  'hsl(' + (hue - 6) + ',' + (sat + 10) + '%,' + Math.max(16, baseL - 28) + '%)',
                        capLight: isPeak ? '#FFF5CC' : 'hsl(' + (hue + 6) + ',' + (sat + 10) + '%,' + Math.min(96, baseL + 26) + '%)',
                        capDark:  'hsl(' + (hue + 2) + ',' + (sat + 4) + '%,' + Math.min(86, baseL + 8) + '%)',
                        rim:      (isH || isPeak) ? '#FFF2B8' : 'rgba(255,244,205,0.45)'
                    };
                }

                function drawTower(cssW, cssH, t, nowMs) {
                    hitZones = [];
                    var padL = 46, padR = 26, padT = 50, padB = 50;
                    var plotW = cssW - padL - padR, plotH = cssH - padT - padB;
                    var n = sortedData.length, step = plotW / n, yBase = padT + plotH;

                    var fg = ctx.createLinearGradient(0, yBase - 10, 0, yBase + 24);
                    fg.addColorStop(0, 'rgba(0,0,0,0)');
                    fg.addColorStop(0.5, t.floor);
                    fg.addColorStop(1, 'rgba(0,0,0,0)');
                    ctx.fillStyle = fg;
                    ctx.fillRect(padL - 8, yBase - 10, plotW + 18, 34);

                    for (var r = 0; r <= 4; r++) {
                        var gy = Math.round(padT + plotH * (1 - r / 4)) + 0.5;
                        ctx.strokeStyle = t.grid; ctx.lineWidth = 1;
                        ctx.beginPath(); ctx.moveTo(padL, gy); ctx.lineTo(cssW - padR, gy); ctx.stroke();
                    }

                    var maxRev = Math.max(sortedData[n - 1].Revenue || 1, 1);
                    var frontW = Math.max(22, Math.min(60, step * 0.54));
                    var depthX = Math.max(9, Math.min(17, frontW * 0.28));
                    var depthY = Math.max(6, Math.min(11, depthX * 0.65));

                    var heights = sortedData.map(function (d, i) {
                        var realR = Math.pow((d.Revenue || 0) / maxRev, 0.45);
                        var stepR = (i + 1) / n;
                        var targetH = Math.max(28, (0.55 * realR + 0.45 * stepR) * (plotH - 12));
                        var lt = Math.max(0, Math.min(1, (animProg * 1.35) - (i / n) * 0.35));
                        return targetH * easeOutCubic(lt);
                    });

                    ctx.save();
                    ctx.beginPath();
                    sortedData.forEach(function (d, i) {
                        var cx = padL + step * (i + 0.5) - depthX * 0.2;
                        var ty = yBase - heights[i] - depthY;
                        if (i === 0) ctx.moveTo(cx, ty); else ctx.lineTo(cx, ty);
                    });
                    ctx.setLineDash([4, 4]);
                    ctx.strokeStyle = themeMode === 'light' ? 'rgba(184,141,50,0.42)' : 'rgba(240,210,129,0.38)';
                    ctx.lineWidth = 1.5; ctx.stroke();
                    ctx.restore();

                    sortedData.forEach(function (d, i) {
                        var cx = padL + step * (i + 0.5) - depthX * 0.35;
                        var isH = (i === hoverIdx), isDim = (hoverIdx >= 0 && !isH), isPeak = (i === n - 1);
                        var lift = isH ? 7 : 0;
                        var h = heights[i], xL = cx - frontW / 2, xR = cx + frontW / 2;
                        var yBot = yBase - lift, yTop = yBot - h, taper = frontW * 0.09;
                        var pal = goldFaces(i, n, isH, isPeak);

                        ctx.save();
                        if (isDim) ctx.globalAlpha = 0.54;

                        // Floor shadow
                        ctx.fillStyle = t.shadow;
                        ctx.beginPath();
                        ctx.ellipse(cx + depthX * 0.55, yBase + 4, frontW * 0.60, 5.5, 0, 0, Math.PI * 2);
                        ctx.fill();

                        // Right 3D side bevel
                        var sg = ctx.createLinearGradient(xR, yTop, xR + depthX, yBot);
                        sg.addColorStop(0, pal.sideTop); sg.addColorStop(1, pal.sideBot);
                        ctx.beginPath();
                        ctx.moveTo(xR - taper, yTop);
                        ctx.lineTo(xR - taper + depthX, yTop - depthY);
                        ctx.lineTo(xR + depthX, yBot - depthY);
                        ctx.lineTo(xR, yBot);
                        ctx.closePath();
                        ctx.fillStyle = sg; ctx.fill();

                        // Front lit metallic face
                        var frg = ctx.createLinearGradient(xL, yTop, xR, yBot);
                        frg.addColorStop(0, pal.frontTop); frg.addColorStop(0.45, pal.frontMid); frg.addColorStop(1, pal.frontBot);
                        ctx.beginPath();
                        ctx.moveTo(xL, yBot); ctx.lineTo(xL + taper, yTop); ctx.lineTo(xR - taper, yTop); ctx.lineTo(xR, yBot);
                        ctx.closePath();
                        ctx.fillStyle = frg; ctx.fill();

                        if (isPeak || isH) {
                            ctx.save(); ctx.clip();
                            var sweep = ((nowMs * 0.00055) % 1.8) - 0.4;
                            var gx = xL + sweep * (frontW + 40);
                            var gl = ctx.createLinearGradient(gx - 22, yTop, gx + 22, yBot);
                            gl.addColorStop(0, 'rgba(255,255,255,0)');
                            gl.addColorStop(0.5, 'rgba(255,252,235,0.34)');
                            gl.addColorStop(1, 'rgba(255,255,255,0)');
                            ctx.fillStyle = gl; ctx.fillRect(xL, yTop, frontW, h);
                            ctx.restore();
                        }

                        // Glossy top cap
                        var cg = ctx.createLinearGradient(xL + taper, yTop - depthY, xR - taper + depthX, yTop);
                        cg.addColorStop(0, pal.capLight); cg.addColorStop(1, pal.capDark);
                        ctx.beginPath();
                        ctx.moveTo(xL + taper, yTop);
                        ctx.lineTo(xL + taper + depthX, yTop - depthY);
                        ctx.lineTo(xR - taper + depthX, yTop - depthY);
                        ctx.lineTo(xR - taper, yTop);
                        ctx.closePath();
                        ctx.fillStyle = cg; ctx.fill();

                        ctx.strokeStyle = pal.rim; ctx.lineWidth = isH ? 1.8 : 1.1;
                        ctx.beginPath();
                        ctx.moveTo(xL + taper, yTop); ctx.lineTo(xR - taper, yTop); ctx.lineTo(xR - taper + depthX, yTop - depthY);
                        ctx.stroke();

                        if (h >= 42) {
                            ctx.fillStyle = '#1C160A';
                            ctx.font = '700 10px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                            ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
                            ctx.fillText(d.OrderCount + ' đơn', cx, yTop + h * 0.56);
                        }

                        if (isPeak) {
                            ctx.fillStyle = '#D4A537';
                            ctx.font = '700 13px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                            ctx.textAlign = 'center'; ctx.textBaseline = 'bottom';
                            ctx.fillText('★', cx + depthX * 0.35, yTop - depthY - 20);
                        }

                        ctx.fillStyle = t.text;
                        ctx.font = (isPeak || isH ? '800' : '700') + ' 11px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                        ctx.textAlign = 'center'; ctx.textBaseline = 'bottom';
                        ctx.fillText(fmtShortVnd(d.Revenue), cx + depthX * 0.35, yTop - depthY - 5);

                        ctx.fillStyle = (isH || isPeak) ? t.text : t.axis;
                        ctx.font = (isPeak || isH ? '700' : '600') + ' 11px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                        ctx.textBaseline = 'top';
                        ctx.fillText(d.Label, cx + depthX * 0.25, yBase + 12);

                        ctx.fillStyle = t.subText;
                        ctx.font = '600 9.5px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                        ctx.fillText('Bậc ' + (i + 1), cx + depthX * 0.25, yBase + 27);

                        ctx.restore();
                        hitZones.push({ idx: i, x: xL - 4, y: yTop - depthY - 24, w: frontW + depthX + 8, h: h + depthY + 42 });
                    });

                    ctx.fillStyle = t.subText;
                    ctx.font = '700 9.5px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                    ctx.textAlign = 'left';
                    ctx.textBaseline = 'top'; ctx.fillText('▲ CAO', 4, padT);
                    ctx.textBaseline = 'bottom'; ctx.fillText('▼ THẤP', 4, yBase);
                }

                function drawStacked(cssW, cssH, t, nowMs) {
                    hitZones = [];
                    var padT = 20, padB = 24, availH = cssH - padT - padB;
                    var n = sortedData.length, gap = 7;
                    var tierH = Math.max(18, (availH - gap * (n - 1)) / n);
                    var cx = cssW * 0.39;
                    var maxBaseW = Math.min(350, cssW * 0.56);
                    var minTopW = Math.max(66, maxBaseW * 0.22);
                    var sideRatio = 0.24;

                    ctx.fillStyle = t.shadow;
                    ctx.beginPath();
                    ctx.ellipse(cx + 8, padT + availH + 5, maxBaseW * 0.52, 8, 0, 0, Math.PI * 2);
                    ctx.fill();

                    sortedData.forEach(function (d, i) {
                        var lt = easeOutCubic(Math.max(0, Math.min(1, (animProg * 1.4) - (i / n) * 0.4)));
                        var y0 = padT + i * (tierH + gap), y1 = y0 + tierH;
                        var wTop = (minTopW + (maxBaseW - minTopW) * (i / n)) * lt;
                        var wBot = (minTopW + (maxBaseW - minTopW) * ((i + 1) / n)) * lt;
                        var isH = (i === hoverIdx), isDim = (hoverIdx >= 0 && !isH), isPeak = (i === n - 1);
                        var shiftX = isH ? 7 : 0, bevelDrop = 4;

                        var ridgeTopX = cx + shiftX + wTop * (0.5 - sideRatio);
                        var ridgeBotX = cx + shiftX + wBot * (0.5 - sideRatio);
                        var leftTopX = cx + shiftX - wTop * 0.5;
                        var leftBotX = cx + shiftX - wBot * 0.5;
                        var rightTopX = cx + shiftX + wTop * 0.5;
                        var rightBotX = cx + shiftX + wBot * 0.5;
                        var pal = goldFaces(i, n, isH, isPeak);

                        ctx.save();
                        if (isDim) ctx.globalAlpha = 0.52;

                        var fg = ctx.createLinearGradient(leftBotX, y0, ridgeBotX, y1);
                        fg.addColorStop(0, pal.frontTop); fg.addColorStop(0.55, pal.frontMid); fg.addColorStop(1, pal.frontBot);
                        ctx.beginPath();
                        ctx.moveTo(leftTopX, y0); ctx.lineTo(ridgeTopX, y0 + bevelDrop);
                        ctx.lineTo(ridgeBotX, y1 + bevelDrop); ctx.lineTo(leftBotX, y1);
                        ctx.closePath();
                        ctx.fillStyle = fg; ctx.fill();

                        if (isPeak || isH) {
                            ctx.save(); ctx.clip();
                            var sweep = ((nowMs * 0.0005) % 1.8) - 0.4;
                            var gx = leftBotX + sweep * (wBot + 60);
                            var gl = ctx.createLinearGradient(gx - 26, y0, gx + 26, y1);
                            gl.addColorStop(0, 'rgba(255,255,255,0)');
                            gl.addColorStop(0.5, 'rgba(255,253,235,0.34)');
                            gl.addColorStop(1, 'rgba(255,255,255,0)');
                            ctx.fillStyle = gl; ctx.fillRect(leftBotX, y0, wBot, tierH + bevelDrop);
                            ctx.restore();
                        }

                        var sg = ctx.createLinearGradient(ridgeTopX, y0, rightBotX, y1);
                        sg.addColorStop(0, pal.sideTop); sg.addColorStop(1, pal.sideBot);
                        ctx.beginPath();
                        ctx.moveTo(ridgeTopX, y0 + bevelDrop); ctx.lineTo(rightTopX, y0);
                        ctx.lineTo(rightBotX, y1); ctx.lineTo(ridgeBotX, y1 + bevelDrop);
                        ctx.closePath();
                        ctx.fillStyle = sg; ctx.fill();

                        ctx.strokeStyle = pal.rim; ctx.lineWidth = isH ? 1.8 : 1.1;
                        ctx.beginPath();
                        ctx.moveTo(leftTopX, y0); ctx.lineTo(ridgeTopX, y0 + bevelDrop); ctx.lineTo(rightTopX, y0);
                        ctx.stroke();

                        ctx.fillStyle = '#181207';
                        ctx.font = (isPeak ? '800' : '700') + ' 11px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                        ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
                        if (wTop > 38) ctx.fillText(d.Label + ' • ' + fmtShortVnd(d.Revenue), (leftBotX + ridgeBotX) / 2, (y0 + y1) / 2 + 2);

                        var edgeX = (rightTopX + rightBotX) / 2;
                        var labelX = cx + maxBaseW * 0.5 + 24;
                        var midY = (y0 + y1) / 2;
                        ctx.strokeStyle = (isH || isPeak) ? '#D4A537' : t.grid; ctx.lineWidth = isH ? 1.6 : 1.1;
                        ctx.beginPath(); ctx.moveTo(edgeX + 4, midY); ctx.lineTo(labelX - 8, midY); ctx.stroke();

                        var pct = totalRev > 0 ? Math.round((d.Revenue / totalRev) * 100) : 0;
                        ctx.fillStyle = (isH || isPeak) ? t.text : t.subText;
                        ctx.font = (isPeak || isH ? '700' : '600') + ' 11px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                        ctx.textAlign = 'left'; ctx.textBaseline = 'middle';
                        ctx.fillText(d.OrderCount + ' đơn (' + pct + '%)' + (isPeak ? ' ★ Cao nhất' : ''), labelX, midY);

                        ctx.restore();
                        hitZones.push({ idx: i, x: leftBotX - 6, y: y0, w: (labelX + 150) - leftBotX, h: tierH + bevelDrop });
                    });
                }

                function frame(nowMs) {
                    if (animProg < 1) animProg = Math.min(1, (nowMs - animStart) / 680);
                    var t = palettes[themeMode];
                    var dpr = window.devicePixelRatio || 1;
                    var cssW = Math.max(300, canvas.parentElement.clientWidth - 24);
                    var cssH = 360;
                    if (canvas.width !== Math.round(cssW * dpr) || canvas.height !== Math.round(cssH * dpr)) {
                        canvas.width = Math.round(cssW * dpr);
                        canvas.height = Math.round(cssH * dpr);
                        canvas.style.height = cssH + 'px';
                    }
                    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

                    var bg = ctx.createLinearGradient(0, 0, 0, cssH);
                    bg.addColorStop(0, t.bgTop); bg.addColorStop(1, t.bgBot);
                    ctx.fillStyle = bg; ctx.fillRect(0, 0, cssW, cssH);

                    if (!sortedData.length) {
                        ctx.fillStyle = t.subText;
                        ctx.font = '600 13px -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif';
                        ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
                        ctx.fillText('Chưa có dữ liệu doanh thu trong khoảng thời gian đã chọn', cssW / 2, cssH / 2);
                        return;
                    }

                    if (styleMode === 'tower') drawTower(cssW, cssH, t, nowMs);
                    else drawStacked(cssW, cssH, t, nowMs);

                    requestAnimationFrame(frame);
                }

                canvas.addEventListener('mousemove', function (e) {
                    var rect = canvas.getBoundingClientRect();
                    var mx = e.clientX - rect.left, my = e.clientY - rect.top;
                    var found = -1;
                    for (var z = 0; z < hitZones.length; z++) {
                        var hz = hitZones[z];
                        if (mx >= hz.x && mx <= hz.x + hz.w && my >= hz.y && my <= hz.y + hz.h) {
                            found = hz.idx; break;
                        }
                    }
                    hoverIdx = found;
                    if (found >= 0 && tooltip) {
                        var d = sortedData[found];
                        var share = totalRev > 0 ? ((d.Revenue / totalRev) * 100).toFixed(1) : '0.0';
                        var aov = d.OrderCount > 0 ? (d.Revenue / d.OrderCount) : 0;
                        tooltip.innerHTML =
                            '<div class="pyramid-tip-head"><span>' + d.Label + '</span><span style="color:#C59A38;font-size:11px;">Bậc ' + (found + 1) + '/' + sortedData.length + '</span></div>' +
                            '<div class="pyramid-tip-row"><span>Doanh thu:</span><strong class="gold">' + (d.RevenueText || fmtFullVnd(d.Revenue)) + '</strong></div>' +
                            '<div class="pyramid-tip-row"><span>Tỷ trọng kỳ:</span><strong>' + share + '%</strong></div>' +
                            '<div class="pyramid-tip-row"><span>Số đơn hàng:</span><strong>' + d.OrderCount + ' đơn</strong></div>' +
                            '<div class="pyramid-tip-row"><span>TB mỗi đơn:</span><strong>' + fmtFullVnd(aov) + '</strong></div>';
                        tooltip.style.display = 'block';
                        var tx = (mx + 235 > rect.width - 10) ? (mx - 235) : (mx + 14);
                        tooltip.style.left = Math.max(8, tx) + 'px';
                        tooltip.style.top = Math.max(8, Math.min(rect.height - 130, my - 20)) + 'px';
                    } else if (tooltip) {
                        tooltip.style.display = 'none';
                    }
                });

                canvas.addEventListener('mouseleave', function () {
                    hoverIdx = -1;
                    if (tooltip) tooltip.style.display = 'none';
                });

                window.StatsPyramid = {
                    setStyle: function (st) {
                        styleMode = st;
                        hoverIdx = -1;
                        animStart = performance.now();
                        animProg = 0;
                        if (document.getElementById('btnPyrTower')) document.getElementById('btnPyrTower').classList.toggle('active', st === 'tower');
                        if (document.getElementById('btnPyrStacked')) document.getElementById('btnPyrStacked').classList.toggle('active', st === 'stacked');
                    },
                    setTheme: function (th) {
                        themeMode = th;
                        if (panel) panel.classList.toggle('is-dark', th === 'dark');
                        if (document.getElementById('btnPyrLight')) document.getElementById('btnPyrLight').classList.toggle('active', th === 'light');
                        if (document.getElementById('btnPyrDark')) document.getElementById('btnPyrDark').classList.toggle('active', th === 'dark');
                    }
                };

                requestAnimationFrame(frame);
            }

            // 2. Render Order Status Donut Chart
            var statusRaw = document.getElementById('<%= hfOrderStatusJson.ClientID %>').value;
            var statusData = [];
            try { statusData = JSON.parse(statusRaw || '[]'); } catch (e) { statusData = []; }

            var donutSvg = document.getElementById('orderStatusDonutSvg');
            var legendEl = document.getElementById('orderStatusLegend');
            if (donutSvg && legendEl) {
                var total = statusData.reduce(function (acc, item) { return acc + item.Count; }, 0);
                var circ = 2 * Math.PI * 58;
                var offset = 0;
                var circles = '<circle cx="80" cy="80" r="58" fill="none" stroke="#EFEAE0" stroke-width="20"/>';
                var legendHtml = '';

                statusData.forEach(function (item) {
                    var pct = total > 0 ? Math.round((item.Count / total) * 100) : 0;
                    var seg = total > 0 ? (item.Count / total) * circ : 0;
                    if (seg > 0) {
                        circles += '<circle cx="80" cy="80" r="58" fill="none" stroke="' + item.Color + '" stroke-width="20" stroke-dasharray="' + Math.max(2, seg - 2) + ' ' + circ + '" stroke-dashoffset="' + (-offset) + '"/>';
                        offset += seg;
                    }
                    legendHtml +=
                        '<div class="legend-row">' +
                        '<span class="legend-left"><span class="legend-dot" style="background:' + item.Color + ';"></span>' + item.Status + '</span>' +
                        '<span class="legend-val">' + item.Count + ' <span>(' + pct + '%)</span></span>' +
                        '</div>';
                });

                donutSvg.innerHTML = circles;
                legendEl.innerHTML = legendHtml;
            }
        })();
    </script>
</asp:Content>
