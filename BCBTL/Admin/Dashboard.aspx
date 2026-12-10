<%@ Page Title="Bảng Điều Khiển Tổng Quan" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="BCBTL.Admin.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="headAdmin" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="AdminMainContent" runat="server">
    <!-- LUXURY ATELIER COMMAND HERO -->
    <div class="atelier-hero">
        <div>
            <div class="hero-eyebrow"><span class="live-dot"></span> KevLouis Boutique • Hoạt Động Trực Tuyến</div>
            <h1>Trung Tâm Điều Hành <span>Haute Horlogerie</span></h1>
            <p class="hero-desc">
                Hệ thống đang trưng bày <strong style="color:#fff;"><asp:Literal ID="litHeroProducts" runat="server">0</asp:Literal> kiệt tác đồng hồ</strong> thuộc <strong style="color:#fff;"><asp:Literal ID="litHeroBrands" runat="server">0</asp:Literal> danh mục</strong>.
                Hiện có <strong style="color:var(--gold-light);"><asp:Literal ID="litHeroLowStock" runat="server">0</asp:Literal> mẫu sắp cạn kho</strong> cần theo dõi.
            </p>
            <div class="hero-actions">
                <a href="ManageProducts.aspx" class="btn btn-gold">+ Thêm Đồng Hồ Mới</a>
                <a href="Statistics.aspx" class="btn btn-glass">Xem Thống Kê Chi Tiết →</a>
                <a href="ManageOrders.aspx" class="btn btn-glass">Quản Lý Đơn Hàng</a>
            </div>
        </div>

        <div class="hero-showcase">
            <asp:Repeater ID="rptHeroWatches" runat="server">
                <ItemTemplate>
                    <a href="ManageProducts.aspx" class='hero-watch-pill <%# Container.ItemIndex == 1 ? "featured" : "" %>'>
                        <div class="hero-watch-img">
                            <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' alt='<%# Eval("Title") %>' />
                        </div>
                        <strong><%# Eval("Title") %></strong>
                        <small><%# string.Format("{0:N0} ₫", Eval("Price")) %></small>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

    <!-- 4-COLUMN KPI CARDS WITH SPARKLINES -->
    <div class="kpi-grid">
        <div class="kpi-card" style="--kpi-accent:#1D4ED8; --kpi-bg:#EFF6FF;">
            <div class="kpi-head">
                <span class="kpi-label">Tổng Sản Phẩm</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="6"/><polyline points="12 10 12 12 13.5 13.5"/><path d="M9.5 6.5 10 3h4l.5 3.5M9.5 17.5 10 21h4l.5-3.5"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litTotalProducts" runat="server">0</asp:Literal></div>
                <svg class="kpi-spark" viewBox="0 0 72 28"><path d="M2 22 L16 19 L30 21 L44 12 L58 10 L70 5" fill="none" stroke="#1D4ED8" stroke-width="2.2" stroke-linecap="round"/></svg>
            </div>
            <div class="kpi-foot"><span>Mẫu đồng hồ đang bán</span><span class="kpi-trend trend-up">3D Ready</span></div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#B8903D; --kpi-bg:#FAF3E3;">
            <div class="kpi-head">
                <span class="kpi-label">Thương Hiệu / Menu</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2 2 7l10 5 10-5-10-5Z"/><path d="m2 17 10 5 10-5"/><path d="m2 12 10 5 10-5"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litTotalBrands" runat="server">0</asp:Literal></div>
                <svg class="kpi-spark" viewBox="0 0 72 28"><path d="M2 20 L18 18 L34 15 L50 15 L70 9" fill="none" stroke="#B8903D" stroke-width="2.2" stroke-linecap="round"/></svg>
            </div>
            <div class="kpi-foot"><span>Danh mục đang bật</span><span class="kpi-trend trend-gold">Thụy Sĩ &amp; Nhật</span></div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#8F1D24; --kpi-bg:#FDF2F2;">
            <div class="kpi-head">
                <span class="kpi-label">Tổng Đơn Hàng</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litTotalOrders" runat="server">0</asp:Literal></div>
                <svg class="kpi-spark" viewBox="0 0 72 28"><path d="M2 24 L20 24 L38 22 L54 14 L70 8" fill="none" stroke="#8F1D24" stroke-width="2.2" stroke-linecap="round"/></svg>
            </div>
            <div class="kpi-foot"><span>Đơn ghi nhận trên hệ thống</span><a href="ManageOrders.aspx" class="kpi-trend trend-gold" style="text-decoration:none;">Xử lý →</a></div>
        </div>

        <div class="kpi-card" style="--kpi-accent:#137A40; --kpi-bg:#ECFBF2;">
            <div class="kpi-head">
                <span class="kpi-label">Doanh Số Ước Tính</span>
                <span class="kpi-icon"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="2" x2="12" y2="22"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg></span>
            </div>
            <div class="kpi-mid">
                <div class="kpi-value"><asp:Literal ID="litTotalRevenue" runat="server">0 ₫</asp:Literal></div>
                <svg class="kpi-spark" viewBox="0 0 72 28"><path d="M2 24 L16 20 L32 17 L48 11 L70 4" fill="none" stroke="#137A40" stroke-width="2.2" stroke-linecap="round"/></svg>
            </div>
            <div class="kpi-foot"><span>Đơn không bị hủy</span><a href="Statistics.aspx" class="kpi-trend trend-up" style="text-decoration:none;">Báo cáo →</a></div>
        </div>
    </div>

    <!-- FEATURED HD WATCH SHOWCASE -->
    <div class="panel">
        <div class="panel-header">
            <div>
                <div class="panel-title-wrap"><h3>Kiệt Tác Nổi Bật Trong Kho</h3></div>
                <div class="panel-sub">Hiển thị trực quan các mẫu đồng hồ giá trị cao kèm tình trạng tồn kho</div>
            </div>
            <a href="ManageProducts.aspx" class="btn btn-outline btn-sm">Xem toàn bộ kho →</a>
        </div>
        <div class="panel-body">
            <div class="showcase-grid-4">
                <asp:Repeater ID="rptFeaturedWatches" runat="server">
                    <ItemTemplate>
                        <div class="watch-card">
                            <div class="watch-card-media">
                                <span class="media-badge-tl"><%# Eval("CategoryName") %></span>
                                <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' alt='<%# Eval("Title") %>' />
                            </div>
                            <div class="watch-card-body">
                                <div class="watch-brand-tag"><%# Eval("CategoryName") %></div>
                                <div class="watch-card-title"><%# Eval("Title") %></div>
                                <div class="watch-price-row">
                                    <span class="watch-price-now"><%# string.Format("{0:N0} ₫", Eval("Price")) %></span>
                                </div>
                                <div class="watch-card-foot">
                                    <span class='stock-pill <%# Convert.ToInt32(Eval("StockQuantity")) <= 5 ? "stock-low" : "stock-ok" %>'>
                                        Còn <%# Eval("StockQuantity") %> chiếc
                                    </span>
                                    <a href="ManageProducts.aspx" class="btn btn-outline btn-sm">Quản lý</a>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>

    <!-- RECENT ORDERS & LOW STOCK ALERTS -->
    <div class="dashboard-main-grid">
        <!-- RECENT ORDERS -->
        <div class="panel">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Đơn Hàng Mới Nhận Gần Đây</h3></div>
                    <div class="panel-sub">5 đơn đặt hàng gần nhất từ khách hàng</div>
                </div>
                <a href="ManageOrders.aspx" class="btn btn-outline btn-sm">Xem tất cả đơn hàng →</a>
            </div>
            <div class="panel-body no-pad">
                <div class="table-responsive">
                    <asp:GridView ID="gvRecentOrders" runat="server" AutoGenerateColumns="False" CssClass="admin-table" GridLines="None">
                        <Columns>
                            <asp:TemplateField HeaderText="Mã Đơn">
                                <ItemTemplate><span class="order-id-pill">#<%# Eval("OrderID") %></span></ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="CustomerName" HeaderText="Khách Hàng" />
                            <asp:BoundField DataField="CustomerPhone" HeaderText="Số ĐT" ItemStyle-CssClass="nowrap" />
                            <asp:TemplateField HeaderText="Tổng Tiền" ItemStyle-CssClass="text-right">
                                <ItemTemplate>
                                    <span class="price-cell"><%# string.Format("{0:N0} ₫", Eval("TotalAmount")) %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Trạng Thái">
                                <ItemTemplate>
                                    <span class='status-badge <%# GetStatusClass(Eval("Status") as string) %>'>
                                        <%# Eval("Status") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-right">
                                <ItemTemplate>
                                    <a href='ManageOrders.aspx?viewId=<%# Eval("OrderID") %>' class="btn btn-primary btn-sm">Chi tiết</a>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div style="padding: 24px; text-align: center; color: var(--text-muted);">Chưa có đơn đặt hàng nào gần đây.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <!-- LOW STOCK WARNING -->
        <div class="panel">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap">
                        <span style="color:var(--amber);display:inline-flex;">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
                        </span>
                        <h3>Cảnh Báo Tồn Kho</h3>
                    </div>
                    <div class="panel-sub">Sản phẩm còn ≤ 5 chiếc</div>
                </div>
                <a href="ManageProducts.aspx" class="btn btn-outline btn-sm">Quản lý kho</a>
            </div>
            <div class="panel-body no-pad">
                <asp:GridView ID="gvLowStock" runat="server" AutoGenerateColumns="False" CssClass="admin-table" GridLines="None">
                    <Columns>
                        <asp:TemplateField HeaderText="Sản Phẩm">
                            <ItemTemplate>
                                <div class="product-cell">
                                    <span class="watch-photo-thumb">
                                        <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' alt="" />
                                    </span>
                                    <div class="low-stock-info">
                                        <strong><%# Eval("Title") %></strong>
                                        <small><%# Eval("CategoryName") %></small>
                                        <div class="mini-stock-bar"><span style='<%# "width:" + Math.Min(100, Convert.ToInt32(Eval("StockQuantity")) * 20) + "%;" %>'></span></div>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Còn Lại" ItemStyle-CssClass="text-right">
                            <ItemTemplate>
                                <span class="stock-pill stock-low"><%# Eval("StockQuantity") %> chiếc</span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div style="padding: 24px; text-align: center; color: var(--emerald); font-weight: 700;">✔ Tất cả sản phẩm đều đảm bảo tồn kho dồi dào.</div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
