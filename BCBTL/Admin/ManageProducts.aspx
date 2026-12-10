<%@ Page Title="Quản Lý Sản Phẩm Đồng Hồ" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="ManageProducts.aspx.cs" Inherits="BCBTL.Admin.ManageProducts" %>

<asp:Content ID="Content1" ContentPlaceHolderID="headAdmin" runat="server">
    <style>
        .current-img-box { margin-top: 8px; display: flex; align-items: center; gap: 10px; }
        .current-img-box img { width: 46px; height: 46px; border-radius: 8px; border: 1px solid var(--border-strong); object-fit: contain; background: #fff; padding: 3px; }
        .form-collapse-body.is-hidden { display: none; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="AdminMainContent" runat="server">
    <!-- FORM ADD / EDIT PRODUCT -->
    <div class="panel" id="productFormCard">
        <div class="panel-header">
            <div>
                <div class="panel-title-wrap">
                    <h3><asp:Literal ID="litFormTitle" runat="server">Thêm Đồng Hồ Mới</asp:Literal></h3>
                </div>
                <div class="panel-sub">Nhập đầy đủ thông số kỹ thuật, giá bán và đường kính mặt (phục vụ Thử đồng hồ 3D)</div>
            </div>
            <div style="display:flex;gap:8px;align-items:center;">
                <asp:Button ID="btnCancelEdit" runat="server" Text="Hủy Sửa ✕" CssClass="btn btn-secondary btn-sm" Visible="false" OnClick="btnCancelEdit_Click" />
                <button type="button" class="btn btn-outline btn-sm" id="btnToggleProdForm" onclick="toggleProdFormBody()">Thu gọn / Mở form</button>
            </div>
        </div>

        <div class="panel-body form-collapse-body" id="prodFormBody">
            <asp:HiddenField ID="hfEditProductId" runat="server" Value="" />
            <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="alert-msg alert-success"></asp:Label>

            <div class="form-grid-3">
                <div class="form-group">
                    <label>Tên đồng hồ (*):</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="VD: Seiko Presage Cocktail Time..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Thương hiệu (Hãng sản xuất):</label>
                    <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="form-group">
                    <label>Phân loại Giới tính:</label>
                    <asp:DropDownList ID="ddlGender" runat="server" CssClass="form-control">
                        <asp:ListItem Value="1" Selected="True">Đồng hồ Nam</asp:ListItem>
                        <asp:ListItem Value="2">Đồng hồ Nữ</asp:ListItem>
                        <asp:ListItem Value="0">Đôi / Unisex</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="form-grid-3">
                <div class="form-group">
                    <label>Giá bán thực tế (VNĐ) (*):</label>
                    <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control" Text="0"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Giá niêm yết ban đầu (VNĐ):</label>
                    <asp:TextBox ID="txtOriginalPrice" runat="server" CssClass="form-control" Text="0"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Số lượng tồn kho (Chiếc):</label>
                    <asp:TextBox ID="txtStockQuantity" runat="server" CssClass="form-control" Text="20"></asp:TextBox>
                </div>
            </div>

            <div class="form-grid-3">
                <div class="form-group">
                    <label>Ảnh đại diện sản phẩm:</label>
                    <asp:FileUpload ID="fuProductImage" runat="server" CssClass="form-control" />
                    <asp:Panel ID="pnlCurrentImg" runat="server" Visible="false" CssClass="current-img-box">
                        <asp:Image ID="imgCurrentPreview" runat="server" />
                        <span style="font-size: 12px; color: var(--text-muted);">(Để trống nếu giữ nguyên ảnh cũ)</span>
                    </asp:Panel>
                </div>

                <div class="form-group">
                    <label>Đường kính mặt đồng hồ (mm):</label>
                    <asp:TextBox ID="txtCaseDiameter" runat="server" CssClass="form-control" placeholder="VD: 40 hoặc 42.5"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Phần trăm giảm giá (%):</label>
                    <asp:TextBox ID="txtDiscountPercent" runat="server" CssClass="form-control" Text="0"></asp:TextBox>
                </div>
            </div>

            <div class="form-grid-2">
                <div class="form-group">
                    <label>Mô tả tóm tắt ngắn:</label>
                    <asp:TextBox ID="txtSummary" runat="server" CssClass="form-control" placeholder="Mô tả ngắn hiển thị ở card sản phẩm..."></asp:TextBox>
                </div>
                <div class="form-group">
                    <label>Thông số kỹ thuật &amp; Mô tả chi tiết (HTML):</label>
                    <asp:TextBox ID="txtContents" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control" placeholder="Đường kính mặt 40mm, Kính Sapphire, Chịu nước 10ATM..."></asp:TextBox>
                </div>
            </div>

            <div style="display:flex;justify-content:flex-end;">
                <asp:Button ID="btnSaveProduct" runat="server" Text="✓ LƯU SẢN PHẨM" CssClass="btn btn-success" OnClick="btnSaveProduct_Click" />
            </div>
        </div>
    </div>

    <!-- LIST OF PRODUCTS -->
    <div class="panel">
        <div class="panel-header">
            <div>
                <div class="panel-title-wrap">
                    <h3>Danh Sách Sản Phẩm Trong CSDL</h3>
                    <span class="order-id-pill"><asp:Literal ID="litProductCount" runat="server">0</asp:Literal> sản phẩm</span>
                </div>
                <div class="panel-sub">Thu gọn thanh menu trái (phím [) để xem trọn vẹn bảng sản phẩm</div>
            </div>
        </div>

        <!-- SEARCH & FILTER TOOLBAR -->
        <div class="toolbar">
            <div class="filter-bar">
                <asp:TextBox ID="txtSearchKey" runat="server" CssClass="form-control" placeholder="Tìm theo tên đồng hồ..." Width="260px"></asp:TextBox>
                <asp:DropDownList ID="ddlFilterCategory" runat="server" CssClass="form-control" Width="200px" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterCategory_SelectedIndexChanged"></asp:DropDownList>
                <asp:Button ID="btnSearch" runat="server" Text="Tìm kiếm" CssClass="btn btn-primary" OnClick="btnSearch_Click" />
                <asp:Button ID="btnResetFilter" runat="server" Text="Làm mới" CssClass="btn btn-secondary" OnClick="btnResetFilter_Click" />
            </div>
        </div>

        <!-- GRIDVIEW -->
        <div class="panel-body no-pad">
            <div class="table-responsive">
                <asp:GridView ID="gvProducts" runat="server" AutoGenerateColumns="False" DataKeyNames="ID_P"
                    CssClass="admin-table" AllowPaging="True" PageSize="8" GridLines="None"
                    OnPageIndexChanging="gvProducts_PageIndexChanging" OnRowCommand="gvProducts_RowCommand">
                    <Columns>
                        <asp:TemplateField HeaderText="Mã" ItemStyle-Width="64px">
                            <ItemTemplate><span class="order-id-pill">#<%# Eval("ID_P") %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Hình Ảnh" ItemStyle-Width="70px">
                            <ItemTemplate>
                                <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' class="table-img" alt="" />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="Title" HeaderText="Tên Đồng Hồ" />
                        <asp:BoundField DataField="CategoryName" HeaderText="Hãng" ItemStyle-CssClass="nowrap" />
                        <asp:TemplateField HeaderText="Giới Tính" ItemStyle-CssClass="nowrap">
                            <ItemTemplate>
                                <%# Convert.ToInt32(Eval("Gender")) == 1 ? "Nam" : (Convert.ToInt32(Eval("Gender")) == 2 ? "Nữ" : "Unisex") %>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="DiameterText" HeaderText="Đường Kính" ItemStyle-CssClass="nowrap" />
                        <asp:TemplateField HeaderText="Giá Bán" ItemStyle-CssClass="text-right">
                            <ItemTemplate>
                                <span class="price-cell"><%# string.Format("{0:N0} ₫", Eval("Price")) %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Tồn Kho" ItemStyle-CssClass="text-center">
                            <ItemTemplate>
                                <span class='stock-pill <%# Convert.ToInt32(Eval("StockQuantity")) <= 5 ? "stock-low" : "stock-ok" %>'>
                                    <%# Eval("StockQuantity") %> chiếc
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-right nowrap">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditItem" CommandArgument='<%# Eval("ID_P") %>' CssClass="btn btn-outline btn-sm">Sửa</asp:LinkButton>
                                <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteItem" CommandArgument='<%# Eval("ID_P") %>' CssClass="btn btn-danger btn-sm" OnClientClick="return confirm('Bạn có chắc chắn muốn xóa chiếc đồng hồ này không?');">Xóa</asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <PagerStyle CssClass="pagination-row" />
                    <EmptyDataTemplate>
                        <div style="padding: 30px; text-align: center; color: var(--text-muted);">Không tìm thấy sản phẩm nào phù hợp với bộ lọc.</div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>
    </div>

    <script>
        function toggleProdFormBody() {
            var body = document.getElementById('prodFormBody');
            if (body) body.classList.toggle('is-hidden');
        }
    </script>
</asp:Content>
