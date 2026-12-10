<%@ Page Title="Quản Lý Đơn Đặt Hàng" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="ManageOrders.aspx.cs" Inherits="BCBTL.Admin.ManageOrders" %>

<asp:Content ID="Content1" ContentPlaceHolderID="headAdmin" runat="server">
    <style>
        .order-meta-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 14px; margin-bottom: 18px; background: var(--bg-subtle); padding: 14px 16px; border-radius: 10px; border: 1px solid var(--border-color); }
        .order-meta-item small { display: block; color: var(--text-muted); font-size: 11px; margin-bottom: 3px; text-transform: uppercase; font-weight: 700; letter-spacing: 0.08em; }
        .order-meta-item strong { font-size: 13.5px; color: var(--obsidian); }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="AdminMainContent" runat="server">
    <!-- ORDER DETAIL PANEL -->
    <asp:Panel ID="pnlOrderDetail" runat="server" Visible="false" CssClass="panel" style="border: 1.5px solid var(--gold); box-shadow: var(--shadow-md);">
        <div class="panel-header">
            <div>
                <div class="panel-title-wrap">
                    <h3>Chi Tiết Đơn Hàng #<asp:Literal ID="litDetailOrderId" runat="server"></asp:Literal></h3>
                </div>
                <div class="panel-sub">Kiểm tra thông tin giao hàng, sản phẩm đã đặt và cập nhật trạng thái đơn</div>
            </div>
            <asp:Button ID="btnCloseDetail" runat="server" Text="Đóng Chi Tiết ✕" CssClass="btn btn-secondary btn-sm" OnClick="btnCloseDetail_Click" />
        </div>

        <div class="panel-body">
            <asp:Label ID="lblDetailMsg" runat="server" Visible="false" CssClass="alert-msg alert-success"></asp:Label>

            <div class="order-meta-grid">
                <div class="order-meta-item">
                    <small>Khách Hàng</small>
                    <strong><asp:Literal ID="litDetailCustomerName" runat="server"></asp:Literal></strong>
                </div>
                <div class="order-meta-item">
                    <small>Số Điện Thoại</small>
                    <strong><asp:Literal ID="litDetailPhone" runat="server"></asp:Literal></strong>
                </div>
                <div class="order-meta-item">
                    <small>Email</small>
                    <strong><asp:Literal ID="litDetailEmail" runat="server"></asp:Literal></strong>
                </div>
                <div class="order-meta-item">
                    <small>Ngày Đặt Hàng</small>
                    <strong><asp:Literal ID="litDetailDate" runat="server"></asp:Literal></strong>
                </div>
            </div>

            <div style="margin-bottom: 18px; background: #fff; padding: 13px 16px; border-radius: 10px; border: 1px solid var(--border-color);">
                <div style="font-weight: 700; margin-bottom: 3px; font-size: 12px; text-transform: uppercase; letter-spacing: 0.08em; color: var(--text-muted);">Địa chỉ giao hàng</div>
                <div style="font-weight: 600;"><asp:Literal ID="litDetailAddress" runat="server"></asp:Literal></div>
                <div style="font-style: italic; color: var(--text-muted); margin-top: 4px; font-size: 12.5px;">Ghi chú: <asp:Literal ID="litDetailNotes" runat="server">Không có</asp:Literal></div>
            </div>

            <!-- ITEMS IN ORDER -->
            <div class="table-responsive" style="border: 1px solid var(--border-color); border-radius: 10px; overflow: hidden;">
                <asp:GridView ID="gvOrderItems" runat="server" AutoGenerateColumns="False" CssClass="admin-table" GridLines="None">
                    <Columns>
                        <asp:TemplateField HeaderText="Hình Ảnh" ItemStyle-Width="68px">
                            <ItemTemplate>
                                <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' class="table-img" alt="" />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="Title" HeaderText="Tên Đồng Hồ" />
                        <asp:BoundField DataField="Quantity" HeaderText="Số Lượng" ItemStyle-CssClass="text-center" />
                        <asp:TemplateField HeaderText="Đơn Giá" ItemStyle-CssClass="text-right nowrap">
                            <ItemTemplate><%# string.Format("{0:N0} ₫", Eval("UnitPrice")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Thành Tiền" ItemStyle-CssClass="text-right">
                            <ItemTemplate><span class="price-cell"><%# string.Format("{0:N0} ₫", Eval("LineTotal")) %></span></ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <!-- UPDATE STATUS & TOTAL -->
            <div style="margin-top: 18px; padding-top: 16px; border-top: 1px solid var(--border-color); display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 14px;">
                <div style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap;">
                    <label style="font-weight: 700; font-size: 12.5px;">Cập nhật trạng thái:</label>
                    <asp:DropDownList ID="ddlUpdateStatus" runat="server" CssClass="form-control" Width="190px">
                        <asp:ListItem Value="Chờ xử lý">Chờ xử lý</asp:ListItem>
                        <asp:ListItem Value="Đã xác nhận">Đã xác nhận</asp:ListItem>
                        <asp:ListItem Value="Đang giao">Đang giao</asp:ListItem>
                        <asp:ListItem Value="Đã hoàn tất">Đã hoàn tất</asp:ListItem>
                        <asp:ListItem Value="Đã hủy">Đã hủy</asp:ListItem>
                    </asp:DropDownList>
                    <asp:Button ID="btnUpdateStatus" runat="server" Text="Cập Nhật Trạng Thái" CssClass="btn btn-primary" OnClick="btnUpdateStatus_Click" />
                </div>

                <div style="font-size: 14px;">
                    Tổng thanh toán: <strong style="font-family:var(--font-serif); color: var(--crimson); font-size: 26px; margin-left: 6px;"><asp:Literal ID="litDetailTotal" runat="server"></asp:Literal></strong>
                </div>
            </div>
        </div>
    </asp:Panel>

    <!-- ORDERS LIST -->
    <div class="panel">
        <div class="panel-header">
            <div>
                <div class="panel-title-wrap"><h3>Danh Sách Đơn Đặt Hàng</h3></div>
                <div class="panel-sub">Theo dõi và cập nhật trạng thái xử lý đơn hàng theo thời gian thực</div>
            </div>
            <div class="filter-bar">
                <span style="font-size:12px;font-weight:700;color:var(--text-muted);">Lọc trạng thái:</span>
                <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-control" Width="190px" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterStatus_SelectedIndexChanged">
                    <asp:ListItem Value="ALL">-- Tất cả trạng thái --</asp:ListItem>
                    <asp:ListItem Value="Chờ xử lý">Chờ xử lý</asp:ListItem>
                    <asp:ListItem Value="Đã xác nhận">Đã xác nhận</asp:ListItem>
                    <asp:ListItem Value="Đang giao">Đang giao</asp:ListItem>
                    <asp:ListItem Value="Đã hoàn tất">Đã hoàn tất</asp:ListItem>
                    <asp:ListItem Value="Đã hủy">Đã hủy</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>

        <div class="panel-body no-pad">
            <div class="table-responsive">
                <asp:GridView ID="gvOrders" runat="server" AutoGenerateColumns="False" DataKeyNames="OrderID"
                    CssClass="admin-table" AllowPaging="True" PageSize="10" GridLines="None"
                    OnPageIndexChanging="gvOrders_PageIndexChanging" OnRowCommand="gvOrders_RowCommand">
                    <Columns>
                        <asp:TemplateField HeaderText="Mã Đơn" ItemStyle-Width="74px">
                            <ItemTemplate><span class="order-id-pill">#<%# Eval("OrderID") %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="CustomerName" HeaderText="Khách Hàng" />
                        <asp:BoundField DataField="CustomerPhone" HeaderText="Số ĐT" ItemStyle-CssClass="nowrap" />
                        <asp:BoundField DataField="DeliveryAddress" HeaderText="Địa Chỉ Nhận Hàng" />
                        <asp:TemplateField HeaderText="Ngày Đặt" ItemStyle-CssClass="nowrap">
                            <ItemTemplate><%# string.Format("{0:dd/MM/yyyy HH:mm}", Eval("OrderDate")) %></ItemTemplate>
                        </asp:TemplateField>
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
                        <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-right nowrap">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnView" runat="server" CommandName="ViewOrder" CommandArgument='<%# Eval("OrderID") %>' CssClass="btn btn-primary btn-sm">Xem Chi Tiết</asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <PagerStyle CssClass="pagination-row" />
                    <EmptyDataTemplate>
                        <div style="padding: 30px; text-align: center; color: var(--text-muted);">Không có đơn hàng nào theo bộ lọc này.</div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
