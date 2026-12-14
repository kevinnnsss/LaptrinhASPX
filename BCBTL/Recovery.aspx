<%@ Page Language="C#" MasterPageFile="~/Site.Master" Title="Khôi phục mật khẩu | KevLouis" %>
<%@ Import Namespace="BCBTL" %>
<%@ Import Namespace="System.Linq" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<section class="kl">
<h1>Khôi phục mật khẩu</h1>
<script runat="server">
protected void SubmitRecovery(object sender, EventArgs e)
{
    try
    {
        if (sender == sendLink)
        {
            if (account.Text.Trim().Length == 0 || !email.Text.Contains("@")) {
                result.Text = "Hãy nhập tên đăng nhập và email hợp lệ."; return;
            }
            CustomerTools.RequestReset(account.Text.Trim(), email.Text.Trim());
            result.Text = "Nếu thông tin khớp với tài khoản khách hàng, bạn sẽ nhận được liên kết qua email. Hãy kiểm tra cả thư rác.";
        }
        else
        {
            var password = newPass.Text.Trim();
            if (password.Length < 8 || password.Length > 128 || password != confirm.Text.Trim()) {
                result.Text = "Nhập hai mật khẩu giống nhau, từ 8 đến 128 ký tự."; return;
            }
            result.Text = CustomerTools.Reset(key.Value, password)
                ? "Đã đổi mật khẩu. Bạn có thể đăng nhập ngay."
                : "Liên kết không hợp lệ hoặc đã hết hạn. Hãy yêu cầu liên kết mới.";
            key.Value = "";
        }
    }
    catch (Exception) { result.Text = "Dịch vụ khôi phục tạm thời chưa sẵn sàng."; }
}
</script>
<div class="box">
<asp:HiddenField ID="key" runat="server"/>
<asp:Panel runat="server" ID="requestBox" ClientIDMode="Static" DefaultButton="sendLink">
<p>Dành cho khách hàng đã đăng ký email. Liên kết có hiệu lực 15 phút.</p>
<label>Tên đăng nhập<asp:TextBox runat="server" ID="account" MaxLength="50"/></label>
<label>Email đăng ký<asp:TextBox runat="server" ID="email" TextMode="Email" MaxLength="320"/></label>
<asp:Button ID="sendLink" runat="server" Text="Gửi liên kết" OnClick="SubmitRecovery"/>
</asp:Panel>
<asp:Panel runat="server" ID="changeBox" ClientIDMode="Static" DefaultButton="changePass" style="display:none">
<label>Mật khẩu mới (ít nhất 8 ký tự)<asp:TextBox runat="server" ID="newPass" TextMode="Password" MaxLength="128"/></label>
<label>Nhập lại mật khẩu<asp:TextBox runat="server" ID="confirm" TextMode="Password" MaxLength="128"/></label>
<asp:Button ID="changePass" runat="server" Text="Đổi mật khẩu" OnClick="SubmitRecovery"/>
</asp:Panel>
<p role="status"><asp:Literal runat="server" ID="result"/></p>
<a href="Login.aspx">Quay lại đăng nhập</a>
</div>
<script>
(function(){
 const field=document.getElementById('<%= key.ClientID %>');
 if(/^#[A-F0-9]{64}$/.test(location.hash)){
   field.value=location.hash.slice(1);
   history.replaceState(null,'',location.pathname);
 }
 if(field.value){
   document.getElementById('requestBox').style.display='none';
   document.getElementById('changeBox').style.display='block';
 }
})();
</script>
</section>
</asp:Content>
