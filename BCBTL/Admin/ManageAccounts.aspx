<%@ Page Title="Quản Lý Tài Khoản & Phân Quyền" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="ManageAccounts.aspx.cs" Inherits="BCBTL.Admin.ManageAccounts" %>

<asp:Content ID="Content1" ContentPlaceHolderID="headAdmin" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="AdminMainContent" runat="server">
    <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="alert-msg alert-success" style="display:block;margin-bottom:14px;"></asp:Label>
    <asp:HiddenField ID="hfEditUsername" runat="server" />

    <div class="split-layout">
        <!-- LEFT: FORM ADD / EDIT ACCOUNT -->
        <div class="panel">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3><asp:Literal ID="litFormTitle" runat="server">Tạo Tài Khoản Mới</asp:Literal></h3></div>
                    <div class="panel-sub">Cấp tài khoản mới hoặc sửa tên đăng nhập, họ tên, email &amp; phân quyền</div>
                </div>
            </div>

            <div class="panel-body">
                <div class="form-group">
                    <label>Tên đăng nhập (Username) (*):</label>
                    <asp:TextBox ID="txtNewUsername" runat="server" CssClass="form-control" placeholder="Viết liền không dấu..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Mật khẩu (bỏ trống nếu đang sửa và không đổi):</label>
                    <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Nhập mật khẩu..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Họ và tên đầy đủ (*):</label>
                    <asp:TextBox ID="txtNewFullname" runat="server" CssClass="form-control" placeholder="VD: Nguyễn Văn A..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Email liên hệ:</label>
                    <asp:TextBox ID="txtNewEmail" runat="server" CssClass="form-control" placeholder="email@gmail.com..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Phân quyền hệ thống:</label>
                    <asp:DropDownList ID="ddlNewRole" runat="server" CssClass="form-control">
                        <asp:ListItem Value="2" Selected="True">Khách Hàng (Thành viên - Permission = 2)</asp:ListItem>
                        <asp:ListItem Value="1">Quản Trị Viên (Admin - Permission = 1)</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div style="display:flex;gap:8px;">
                    <asp:Button ID="btnCreateAccount" runat="server" Text="✓ TẠO TÀI KHOẢN MỚI" CssClass="btn btn-success" Width="100%" OnClick="btnCreateAccount_Click" />
                    <asp:Button ID="btnCancelEdit" runat="server" Text="Hủy" CssClass="btn btn-secondary" Visible="false" CausesValidation="false" OnClick="btnCancelEdit_Click" />
                </div>
            </div>
        </div>

        <!-- RIGHT: LIST OF ACCOUNTS -->
        <div class="panel">
            <div class="panel-header">
                <div>
                    <div class="panel-title-wrap"><h3>Danh Sách Tài Khoản &amp; Phân Quyền</h3></div>
                    <div class="panel-sub">Quản lý trạng thái hoạt động, sửa thông tin, khóa/mở khóa, đặt lại mật khẩu và xóa</div>
                </div>
            </div>

            <div class="panel-body no-pad">
                <div class="table-responsive">
                    <asp:GridView ID="gvAccounts" runat="server" AutoGenerateColumns="False" DataKeyNames="Username"
                        CssClass="admin-table" AllowPaging="True" PageSize="10" GridLines="None"
                        OnPageIndexChanging="gvAccounts_PageIndexChanging" OnRowCommand="gvAccounts_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="Username" HeaderText="Tên Đăng Nhập" ItemStyle-CssClass="nowrap" />
                            <asp:BoundField DataField="Fullname" HeaderText="Họ và Tên" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />
                            <asp:TemplateField HeaderText="Quyền Hạn">
                                <ItemTemplate>
                                    <span class='status-badge <%# Convert.ToInt32(Eval("Permission")) == 1 ? "status-confirmed" : "status-completed" %>'>
                                        <%# Convert.ToInt32(Eval("Permission")) == 1 ? "Quản Trị Viên" : "Khách Hàng" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Trạng Thái">
                                <ItemTemplate>
                                    <span class='status-badge <%# Convert.ToBoolean(Eval("Lock")) ? "status-cancelled" : "status-completed" %>'>
                                        <%# Convert.ToBoolean(Eval("Lock")) ? "Đang Bị Khóa" : "Hoạt Động" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-right nowrap">
                                <ItemTemplate>
                                    <asp:LinkButton ID="btnEditAccount" runat="server" CommandName="EditAccount" CommandArgument='<%# Eval("Username") %>'
                                        CausesValidation="false" CssClass="btn btn-outline btn-sm">
                                        Sửa
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnToggleLock" runat="server" CommandName="ToggleLock" CommandArgument='<%# Eval("Username") %>'
                                        CausesValidation="false"
                                        CssClass='<%# Convert.ToBoolean(Eval("Lock")) ? "btn btn-success btn-sm" : "btn btn-danger btn-sm" %>'>
                                        <%# Convert.ToBoolean(Eval("Lock")) ? "Mở Khóa" : "Khóa Lại" %>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnResetPass" runat="server" CommandName="ResetPassword" CommandArgument='<%# Eval("Username") %>'
                                        CausesValidation="false"
                                        CssClass="btn btn-secondary btn-sm" OnClientClick="return confirm('Đặt lại mật khẩu tài khoản này về 123456?');">
                                        Reset Pass
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnDeleteAccount" runat="server" CommandName="DeleteAccount" CommandArgument='<%# Eval("Username") %>'
                                        CausesValidation="false"
                                        Visible='<%# !string.Equals(Convert.ToString(Eval("Username")), "admin", StringComparison.OrdinalIgnoreCase) %>'
                                        CssClass="btn btn-danger btn-sm"
                                        OnClientClick="return confirm('CẢNH BÁO: Xóa vĩnh viễn tài khoản này cùng toàn bộ đơn hàng và dữ liệu liên quan?');">
                                        Xóa
                                    </asp:LinkButton>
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
