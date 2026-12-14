<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="BCBTL.Login" %>

<!DOCTYPE html>
<html lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Đăng Nhập Tài Khoản - KevLouis Haute Horlogerie</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous" />
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="~/Assets/css/style.css?v=20261204_horology3d" />
    <style>
        body.login-obsidian-body {
            background-color: #0B0D10;
            background-image:
                radial-gradient(circle at 20% 25%, rgba(197, 160, 89, 0.14), transparent 45%),
                radial-gradient(circle at 80% 80%, rgba(197, 160, 89, 0.1), transparent 50%);
            min-height: 100vh;
            margin: 0;
        }
        .login-wrapper {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 36px 16px;
        }
        .login-card {
            background: #12161D;
            border: 1px solid rgba(197, 160, 89, 0.42);
            border-radius: 10px;
            box-shadow: 0 24px 54px rgba(0, 0, 0, 0.55);
            width: 100%;
            max-width: 440px;
            padding: 38px 34px;
            color: #F8F6F2;
        }
        .login-header {
            text-align: center;
            margin-bottom: 26px;
        }
        .login-brand {
            font-family: var(--font-serif);
            font-size: 30px;
            font-weight: 700;
            letter-spacing: 0.18em;
            color: #FFFFFF;
            margin-bottom: 4px;
        }
        .login-brand span { color: #C5A059; }
        .login-eyebrow {
            font-size: 10.5px;
            letter-spacing: 0.24em;
            text-transform: uppercase;
            color: #C5A059;
            font-weight: 700;
            margin-bottom: 8px;
        }
        .login-header h2 {
            font-family: var(--font-serif);
            font-size: 26px;
            font-weight: 700;
            color: #F8F6F2;
            margin-bottom: 4px;
        }
        .login-header p {
            font-size: 12.5px;
            color: #A8A398;
        }
        .form-group {
            margin-bottom: 18px;
        }
        .form-group label {
            display: block;
            margin-bottom: 6px;
            font-weight: 600;
            font-size: 12.5px;
            color: #D8D3C8;
        }
        .form-control {
            width: 100%;
            padding: 11px 14px;
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.16);
            border-radius: 6px;
            font-size: 13.5px;
            color: #FFFFFF;
            outline: none;
            transition: all 0.25s ease;
        }
        .form-control:focus {
            border-color: #C5A059;
            background: rgba(255, 255, 255, 0.08);
            box-shadow: 0 0 0 3px rgba(197, 160, 89, 0.16);
        }
        .btn-login {
            width: 100%;
            padding: 13px;
            background: linear-gradient(135deg, #D9B872 0%, #B48C3C 100%);
            color: #0B0D10;
            border: none;
            border-radius: 6px;
            font-size: 12.5px;
            font-weight: 800;
            letter-spacing: 0.14em;
            cursor: pointer;
            text-transform: uppercase;
            transition: all 0.25s ease;
        }
        .btn-login:hover {
            background: linear-gradient(135deg, #E8CB8B 0%, #C5A059 100%);
            transform: translateY(-1px);
            box-shadow: 0 8px 20px rgba(197, 160, 89, 0.28);
        }
        .error-msg {
            color: #FCA5A5;
            background-color: rgba(185, 28, 28, 0.22);
            border: 1px solid rgba(248, 113, 113, 0.45);
            padding: 10px 12px;
            border-radius: 6px;
            font-size: 13px;
            text-align: center;
            margin-top: 16px;
            display: block;
        }
        .login-footer {
            margin-top: 22px;
            padding-top: 16px;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            text-align: center;
            font-size: 12px;
            color: #9E998E;
        }
        .login-footer a {
            color: #E5C98B;
            font-weight: 700;
        }
    </style>
</head>
<body class="login-obsidian-body">
    <form id="formLogin" runat="server">
        <div class="login-wrapper">
            <div class="login-card">
                <div class="login-header">
                    <a href="Default.aspx" style="text-decoration:none;">
                        <div class="login-brand">KEV<span>LOUIS</span></div>
                    </a>
                    <div class="login-eyebrow">Member &amp; Admin Portal</div>
                    <h2>ĐĂNG NHẬP HỆ THỐNG</h2>
                    <p>Bảo mật xác thực mật khẩu chuẩn SHA-256</p>
                </div>

                <div class="form-group">
                    <label>Tên đăng nhập / Tài khoản:</label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Nhập tài khoản (vd: admin hoặc member)..."></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Mật khẩu:</label>
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Nhập mật khẩu (mặc định 123456)..."></asp:TextBox>
                </div>

                <asp:Button ID="btnLogin" runat="server" Text="ĐĂNG NHẬP NGAY" CssClass="btn-login" OnClick="btnLogin_Click" />

                <div style="text-align:center; margin-top:16px; font-size:12.5px; color:#B8B3A8;">
                    <a style="color:#E5C98B" href="Recovery.aspx">Quên mật khẩu?</a><br/>Chưa có tài khoản? <a href="Register.aspx" style="color:#E5C98B; font-weight:700;">Đăng ký thành viên ngay &rarr;</a>
                </div>

                <asp:Label ID="lblError" runat="server" CssClass="error-msg" Visible="false"></asp:Label>

                <div class="login-footer">
                    <p>Tài khoản mẫu: <b style="color:#F8F6F2;">admin</b> (Quản trị) / <b style="color:#F8F6F2;">member</b> (Khách hàng) | Pass: <b style="color:#F8F6F2;">123456</b></p>
                    <p style="margin-top:10px;"><a href="Default.aspx">&larr; Quay về Trang chủ KevLouis</a></p>
                </div>
            </div>
        </div>
    </form>
</body>
</html>
