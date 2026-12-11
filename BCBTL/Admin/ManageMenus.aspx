<%@ Page Title="Quản Lý Danh Mục & Thương Hiệu" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="ManageMenus.aspx.cs" Inherits="BCBTL.Admin.ManageMenus" %>

<asp:Content ID="Content1" ContentPlaceHolderID="headAdmin" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="AdminMainContent" runat="server">
    <div class="split-layout">
        <!-- LEFT: FORM ADD / EDIT MENU -->
        <div class="panel">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap">
                        <h3><asp:Literal ID="litFormTitle" runat="server">Thêm Danh Mục / Thương Hiệu</asp:Literal></h3>
                    </div>
                    <div class="panel-sub">Cấu hình thanh điều hướng &amp; hãng đồng hồ</div>
                </div>
                <asp:Button ID="btnCancelEdit" runat="server" Text="Hủy Sửa ✕" CssClass="btn btn-secondary btn-sm" Visible="false" OnClick="btnCancelEdit_Click" />
            </div>

            <div class="panel-body">
                <asp:HiddenField ID="hfEditMenuId" runat="server" Value="" />
                <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="alert-msg alert-success"></asp:Label>

                <div class="form-group">
                    <label>Tên Menu / Nhãn (*):</label>
                    <asp:TextBox ID="txtLable" runat="server" CssClass="form-control" placeholder="VD: CASIO, SEIKO, ĐỒNG HỒ NAM..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Cấp Menu (Menu Cha):</label>
                    <asp:DropDownList ID="ddlParentMenu" runat="server" CssClass="form-control"></asp:DropDownList>
                </div>

                <div class="form-grid-2">
                    <div class="form-group">
                        <label>Thứ Tự Sắp Xếp:</label>
                        <asp:TextBox ID="txtOrderKey" runat="server" CssClass="form-control" Text="1"></asp:TextBox>
                    </div>
                    <div class="form-group" style="display:flex;align-items:center;padding-top:24px;">
                        <asp:CheckBox ID="chkHide" runat="server" Text=" Tạm ẩn khỏi web" />
                    </div>
                </div>

                <div class="form-group">
                    <label>Đường dẫn liên kết (URL) <span style="font-weight:400;color:#64748b;">(Để trống sẽ tự tạo)</span>:</label>
                    <asp:TextBox ID="txtLink" runat="server" CssClass="form-control" placeholder="Để trống để tự tạo (VD: ProductList.aspx?idmn=...)"></asp:TextBox>
                </div>

                <asp:Button ID="btnSaveMenu" runat="server" Text="✓ LƯU DANH MỤC" CssClass="btn btn-success" Width="100%" OnClick="btnSaveMenu_Click" />
            </div>
        </div>

        <!-- RIGHT: TREE LIST OF MENUS -->
        <div class="panel">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Cây Danh Mục &amp; Thương Hiệu</h3></div>
                    <div class="panel-sub">Phân cấp cha – con hiển thị trên website khách hàng</div>
                </div>
            </div>

            <div class="panel-body no-pad">
                <div class="table-responsive">
                    <asp:GridView ID="gvMenus" runat="server" AutoGenerateColumns="False" DataKeyNames="ID_MN"
                        CssClass="admin-table" AllowPaging="True" PageSize="10" GridLines="None"
                        OnPageIndexChanging="gvMenus_PageIndexChanging" OnRowCommand="gvMenus_RowCommand">
                        <Columns>
                            <asp:TemplateField HeaderText="ID" ItemStyle-Width="56px">
                                <ItemTemplate><span class="order-id-pill"><%# Eval("ID_MN") %></span></ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Tên Danh Mục / Nhãn">
                                <ItemTemplate>
                                    <strong style='<%# Convert.ToInt32(Eval("Parent")) == 0 ? "color:var(--obsidian);font-size:13.5px;" : "padding-left:20px;color:var(--text-secondary);font-weight:600;" %>'>
                                        <%# Convert.ToInt32(Eval("Parent")) == 0 ? "" : "└ " %><%# Eval("Lable") %>
                                    </strong>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="ParentName" HeaderText="Trực Thuộc" ItemStyle-CssClass="nowrap" />
                            <asp:BoundField DataField="UrlLink" HeaderText="Liên Kết (URL)" />
                            <asp:BoundField DataField="OrderKey" HeaderText="Thứ Tự" ItemStyle-CssClass="text-center" />
                            <asp:TemplateField HeaderText="Trạng Thái">
                                <ItemTemplate>
                                    <span class='status-badge <%# Convert.ToBoolean(Eval("Hide")) ? "status-cancelled" : "status-completed" %>'>
                                        <%# Convert.ToBoolean(Eval("Hide")) ? "Đang ẩn" : "Hiển thị" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-right nowrap">
                                <ItemTemplate>
                                    <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditMenu" CommandArgument='<%# Eval("ID_MN") %>' CssClass="btn btn-outline btn-sm">Sửa</asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteMenu" CommandArgument='<%# Eval("ID_MN") %>' CssClass="btn btn-danger btn-sm" OnClientClick="return confirm('Bạn có chắc chắn muốn xóa danh mục này?');">Xóa</asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <PagerStyle CssClass="pagination-row" />
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
