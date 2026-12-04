<%@ Page Title="Đăng Ký Tài Khoản" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="BCBTL.Register" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .register-container { max-width: 520px; margin: 40px auto; }
        .register-card { background: #fff; border-radius: 10px; border: 1px solid var(--border-color); padding: 34px; box-shadow: var(--shadow-md); }
        .register-header { text-align: center; margin-bottom: 24px; }
        .register-header h1 { font-family: var(--font-serif); font-size: 30px; color: var(--obsidian); font-weight: 700; margin-bottom: 6px; }
        .register-header p { color: var(--gray-text); font-size: 13.5px; }

        .form-row { margin-bottom: 16px; }
        .form-row label { display: block; font-weight: 700; font-size: 12.5px; margin-bottom: 6px; color: var(--obsidian); }
        .form-input { width: 100%; padding: 11px 14px; border: 1px solid var(--border-strong); border-radius: 6px; font-size: 13.5px; outline: none; transition: var(--transition); box-sizing: border-box; }
        .form-input:focus { border-color: var(--gold-color); box-shadow: 0 0 0 3px rgba(197, 160, 89, 0.14); }
        .val-error { color: #8B1E24; font-size: 12px; margin-top: 4px; display: block; font-weight: 600; }
        .btn-register-submit { width: 100%; background: var(--obsidian); color: var(--gold-light); padding: 13px; border: 1px solid var(--obsidian); border-radius: 6px; font-weight: 800; font-size: 13px; letter-spacing: 0.12em; text-transform: uppercase; cursor: pointer; transition: var(--transition); margin-top: 10px; }
        .btn-register-submit:hover { background: var(--gold-color); border-color: var(--gold-color); color: var(--obsidian); }
        .register-footer { text-align: center; margin-top: 20px; font-size: 13.5px; color: var(--gray-text); }
        .register-footer a { color: var(--gold-dark); font-weight: 700; text-decoration: none; }
        .register-footer a:hover { text-decoration: underline; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container register-container">
        <div class="register-card">
            <div class="register-header">
                <span class="section-eyebrow">KevLouis Privilege Club</span>
                <h1>TẠO TÀI KHOẢN MỚI</h1>
                <p>Trở thành thành viên để nhận đặc quyền bảo hành và ưu đãi từ KevLouis</p>
            </div>

            <asp:Label ID="lblMsg" runat="server" Visible="false" style="display:block; padding:10px 14px; border-radius:6px; margin-bottom:16px; font-size:13.5px; font-weight:600; background:#fff5f5; color:#c53030; border:1px solid #feb2b2;"></asp:Label>

            <asp:ValidationSummary ID="valSummary" runat="server" HeaderText="Vui lòng kiểm tra lại các mục sau:"
                CssClass="val-error" style="background:#fff5f5; padding:12px; border-radius:6px; border:1px solid #feb2b2; margin-bottom:16px;" />

            <div class="form-row">
                <label>Tên đăng nhập (*):</label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-input" placeholder="Viết liền không dấu (VD: nguyenvanan)..."></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="txtUsername"
                    ErrorMessage="Tên đăng nhập không được để trống!" CssClass="val-error" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revUsername" runat="server" ControlToValidate="txtUsername"
                    ValidationExpression="^[a-zA-Z0-9_]{3,20}$" ErrorMessage="Tên đăng nhập từ 3-20 ký tự chữ và số!"
                    CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="form-row">
                <label>Họ và tên (*):</label>
                <asp:TextBox ID="txtFullname" runat="server" CssClass="form-input" placeholder="VD: Nguyễn Văn An..."></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvFullname" runat="server" ControlToValidate="txtFullname"
                    ErrorMessage="Họ và tên không được để trống!" CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="form-row">
                <label>Số điện thoại (*):</label>
                <asp:TextBox ID="txtPhone" runat="server" CssClass="form-input" placeholder="VD: 0912345678..."></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone"
                    ErrorMessage="Số điện thoại không được để trống!" CssClass="val-error" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone"
                    ValidationExpression="^(0|\+84)[0-9]{9,10}$" ErrorMessage="Số điện thoại Việt Nam không hợp lệ (10 số)!"
                    CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="form-row">
                <label>Địa chỉ Email:</label>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-input" TextMode="Email" placeholder="VD: an.nguyen@gmail.com..."></asp:TextBox>
                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                    ValidationExpression="^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$" ErrorMessage="Địa chỉ Email không đúng định dạng!"
                    CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="form-row">
                <label>Mật khẩu (*):</label>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="form-input" TextMode="Password" placeholder="Tối thiểu 6 ký tự..."></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
                    ErrorMessage="Mật khẩu không được để trống!" CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="form-row">
                <label>Xác nhận lại mật khẩu (*):</label>
                <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-input" TextMode="Password" placeholder="Nhập lại mật khẩu..."></asp:TextBox>
                <asp:CompareValidator ID="cvPassword" runat="server" ControlToValidate="txtConfirmPassword"
                    ControlToCompare="txtPassword" ErrorMessage="Mật khẩu xác nhận không khớp!" CssClass="val-error" Display="Dynamic" />
            </div>

            <asp:Button ID="btnRegisterSubmit" runat="server" Text="HOÀN TẤT ĐĂNG KÝ" CssClass="btn-register-submit" OnClick="btnRegisterSubmit_Click" />

            <div class="register-footer">
                Bạn đã có tài khoản rồi? <a href="Login.aspx">Đăng nhập tại đây ▶</a>
            </div>
        </div>
    </div>
</asp:Content>
