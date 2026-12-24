using System;
using System.Data;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BCBTL.Admin
{
    public partial class ManageAccounts : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindAccountsGrid();
            }
        }

        private void BindAccountsGrid()
        {
            using (var db = DbContextHelper.GetContext())
            {
                var list = db.Acounts.OrderBy(a => a.Permission).ThenBy(a => a.Username).ToList();
                gvAccounts.DataSource = list;
                gvAccounts.DataBind();
            }
        }

        private void ResetFormToCreateMode()
        {
            hfEditUsername.Value = string.Empty;
            litFormTitle.Text = "Tạo Tài Khoản Mới";
            btnCreateAccount.Text = "✓ TẠO TÀI KHOẢN MỚI";
            btnCancelEdit.Visible = false;
            txtNewUsername.Text = "";
            txtNewPassword.Text = "";
            txtNewFullname.Text = "";
            txtNewEmail.Text = "";
            ddlNewRole.SelectedValue = "2";
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ResetFormToCreateMode();
            lblMsg.Visible = false;
        }

        protected void btnCreateAccount_Click(object sender, EventArgs e)
        {
            string editTarget = (hfEditUsername.Value ?? "").Trim();
            string username = txtNewUsername.Text.Trim();
            string password = txtNewPassword.Text.Trim();
            string fullname = txtNewFullname.Text.Trim();
            string email = txtNewEmail.Text.Trim();
            int perm = int.Parse(ddlNewRole.SelectedValue);

            if (!string.IsNullOrEmpty(editTarget))
            {
                SaveAccountEdit(editTarget, username, password, fullname, email, perm);
                return;
            }

            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password) || string.IsNullOrEmpty(fullname))
            {
                ShowMsg("Vui lòng điền đầy đủ Tên đăng nhập, Mật khẩu và Họ tên!", true);
                return;
            }

            using (var db = DbContextHelper.GetContext())
            {
                if (db.Acounts.Any(a => a.Username == username))
                {
                    ShowMsg("Tên đăng nhập '" + Server.HtmlEncode(username) + "' đã tồn tại trên hệ thống!", true);
                    return;
                }

                Acount acc = new Acount
                {
                    Username = username,
                    Password = SecurityHelper.HashPassword(password),
                    Fullname = fullname,
                    Email = string.IsNullOrEmpty(email) ? null : email,
                    Permission = perm,
                    Lock = false,
                    Active = true
                };

                db.Acounts.InsertOnSubmit(acc);
                db.SubmitChanges();

                ShowMsg("Tạo tài khoản '" + Server.HtmlEncode(username) + "' thành công!", false);
                ResetFormToCreateMode();
            }

            BindAccountsGrid();
        }

        private void SaveAccountEdit(string oldUsername, string newUsername, string newPassword, string fullname, string email, int perm)
        {
            if (string.IsNullOrEmpty(newUsername) || string.IsNullOrEmpty(fullname))
            {
                ShowMsg("Tên đăng nhập và Họ tên không được để trống!", true);
                return;
            }

            try
            {
                using (var db = DbContextHelper.GetContext())
                {
                    var acc = db.Acounts.FirstOrDefault(a => a.Username == oldUsername);
                    if (acc == null)
                    {
                        ShowMsg("Không tìm thấy tài khoản cần sửa!", true);
                        return;
                    }

                    bool isRenaming = !string.Equals(oldUsername, newUsername, StringComparison.OrdinalIgnoreCase);
                    if (isRenaming && oldUsername.Equals("admin", StringComparison.OrdinalIgnoreCase))
                    {
                        ShowMsg("Không thể đổi tên đăng nhập của tài khoản quản trị gốc 'admin'!", true);
                        return;
                    }

                    if (isRenaming && db.Acounts.Any(a => a.Username == newUsername))
                    {
                        ShowMsg("Tên đăng nhập mới '" + Server.HtmlEncode(newUsername) + "' đã tồn tại!", true);
                        return;
                    }

                    string oldEmail = (acc.Email ?? "").Trim();
                    string finalEmail = string.IsNullOrEmpty(email) ? null : email;
                    string finalPassword = string.IsNullOrEmpty(newPassword) ? acc.Password : SecurityHelper.HashPassword(newPassword);

                    if (db.Connection.State != ConnectionState.Open) db.Connection.Open();
                    using (var tx = db.Connection.BeginTransaction())
                    {
                        db.Transaction = tx;

                        if (!isRenaming)
                        {
                            db.ExecuteCommand(
                                "UPDATE dbo.Acounts SET Fullname = {0}, Email = {1}, Permission = {2}, Password = {3} WHERE Username = {4}",
                                fullname, (object)finalEmail ?? DBNull.Value, perm, finalPassword, oldUsername);

                            db.ExecuteCommand(
                                "UPDATE dbo.Orders SET CustomerName = {0}, CustomerEmail = {1} WHERE Username = {2} OR (NULLIF({3}, '') IS NOT NULL AND CustomerEmail = {3})",
                                fullname, (object)finalEmail ?? DBNull.Value, oldUsername, oldEmail);
                        }
                        else
                        {
                            db.ExecuteCommand(
                                "INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ({0}, {1}, {2}, {3}, {4}, {5}, {6})",
                                newUsername, finalPassword, fullname, perm, (object)finalEmail ?? DBNull.Value, acc.Lock, acc.Active);

                            db.ExecuteCommand(
                                "UPDATE dbo.Orders SET Username = {0}, CustomerName = {1}, CustomerEmail = {2} WHERE Username = {3} OR (NULLIF({4}, '') IS NOT NULL AND CustomerEmail = {4})",
                                newUsername, fullname, (object)finalEmail ?? DBNull.Value, oldUsername, oldEmail);

                            db.ExecuteCommand("UPDATE dbo.Menus SET UserAdd = {0} WHERE UserAdd = {1}", newUsername, oldUsername);

                            db.ExecuteCommand(
                                "IF OBJECT_ID('dbo.WatchReviews','U') IS NOT NULL UPDATE dbo.WatchReviews SET Username = {0} WHERE Username = {1}; " +
                                "IF OBJECT_ID('dbo.WatchRecovery','U') IS NOT NULL UPDATE dbo.WatchRecovery SET Username = {0} WHERE Username = {1};",
                                newUsername, oldUsername);

                            db.ExecuteCommand("DELETE FROM dbo.Acounts WHERE Username = {0}", oldUsername);
                        }

                        tx.Commit();
                    }
                }

                ShowMsg(string.Format("Đã cập nhật tài khoản '{0}' thành công!", Server.HtmlEncode(newUsername)), false);
                ResetFormToCreateMode();
                BindAccountsGrid();
            }
            catch (Exception ex)
            {
                ShowMsg("Lỗi khi cập nhật tài khoản: " + Server.HtmlEncode(ex.Message), true);
            }
        }

        protected void gvAccounts_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string user = e.CommandArgument?.ToString();
            if (string.IsNullOrEmpty(user)) return;

            try
            {
                using (var db = DbContextHelper.GetContext())
                {
                    var acc = db.Acounts.FirstOrDefault(a => a.Username == user);
                    if (acc == null)
                    {
                        ShowMsg("Tài khoản '" + Server.HtmlEncode(user) + "' không tồn tại hoặc đã bị xóa.", true);
                        BindAccountsGrid();
                        return;
                    }

                    if (e.CommandName == "EditAccount")
                    {
                        hfEditUsername.Value = acc.Username;
                        litFormTitle.Text = "Sửa Tài Khoản: " + Server.HtmlEncode(acc.Username);
                        btnCreateAccount.Text = "✓ LƯU THAY ĐỔI";
                        btnCancelEdit.Visible = true;
                        txtNewUsername.Text = acc.Username;
                        txtNewPassword.Text = "";
                        txtNewFullname.Text = acc.Fullname ?? "";
                        txtNewEmail.Text = acc.Email ?? "";
                        ddlNewRole.SelectedValue = acc.Permission.ToString();
                        ShowMsg("Đang chỉnh sửa tài khoản '" + Server.HtmlEncode(acc.Username) + "' ở khung bên trái.", false);
                        return;
                    }
                    else if (e.CommandName == "ToggleLock")
                    {
                        if (user.Equals(Session["Username"]?.ToString(), StringComparison.OrdinalIgnoreCase) ||
                            user.Equals(Session["AdminUser"]?.ToString(), StringComparison.OrdinalIgnoreCase))
                        {
                            ShowMsg("Bạn không thể tự khóa tài khoản của chính mình!", true);
                            return;
                        }

                        acc.Lock = !acc.Lock;
                        db.SubmitChanges();
                        ShowMsg("Đã " + (acc.Lock ? "khóa" : "mở khóa") + " tài khoản " + Server.HtmlEncode(user) + " thành công!", false);
                    }
                    else if (e.CommandName == "ResetPassword")
                    {
                        acc.Password = SecurityHelper.HashPassword("123456");
                        db.SubmitChanges();
                        ShowMsg("Đã đặt lại mật khẩu của '" + Server.HtmlEncode(user) + "' về '123456' thành công!", false);
                    }
                    else if (e.CommandName == "DeleteAccount")
                    {
                        if (user.Equals("admin", StringComparison.OrdinalIgnoreCase) ||
                            user.Equals(Session["Username"]?.ToString(), StringComparison.OrdinalIgnoreCase) ||
                            user.Equals(Session["AdminUser"]?.ToString(), StringComparison.OrdinalIgnoreCase))
                        {
                            ShowMsg("Không thể xóa tài khoản quản trị hệ thống hoặc tài khoản đang đăng nhập!", true);
                            return;
                        }

                        string accEmail = (acc.Email ?? "").Trim();
                        int deletedOrders = 0;

                        if (db.Connection.State != ConnectionState.Open) db.Connection.Open();
                        using (var tx = db.Connection.BeginTransaction())
                        {
                            db.Transaction = tx;

                            db.ExecuteCommand(
                                "IF OBJECT_ID('dbo.WatchReviews','U') IS NOT NULL DELETE FROM dbo.WatchReviews WHERE Username = {0}; " +
                                "IF OBJECT_ID('dbo.WatchRecovery','U') IS NOT NULL DELETE FROM dbo.WatchRecovery WHERE Username = {0};",
                                user);

                            db.ExecuteCommand(
                                "DELETE FROM dbo.OrderDetails WHERE OrderID IN (SELECT OrderID FROM dbo.Orders WHERE Username = {0} OR (NULLIF({1}, '') IS NOT NULL AND CustomerEmail = {1}))",
                                user, accEmail);

                            deletedOrders = db.ExecuteCommand(
                                "DELETE FROM dbo.Orders WHERE Username = {0} OR (NULLIF({1}, '') IS NOT NULL AND CustomerEmail = {1})",
                                user, accEmail);

                            db.ExecuteCommand("UPDATE dbo.Menus SET UserAdd = 'admin' WHERE UserAdd = {0}", user);
                            db.ExecuteCommand("DELETE FROM dbo.Acounts WHERE Username = {0}", user);

                            tx.Commit();
                        }

                        if (string.Equals(hfEditUsername.Value, user, StringComparison.OrdinalIgnoreCase))
                        {
                            ResetFormToCreateMode();
                        }

                        ShowMsg(string.Format("Đã xóa vĩnh viễn tài khoản '{0}' cùng {1} đơn hàng và toàn bộ dữ liệu liên quan!", Server.HtmlEncode(user), deletedOrders), false);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMsg("Thao tác thất bại: " + Server.HtmlEncode(ex.Message), true);
            }

            BindAccountsGrid();
        }

        protected void gvAccounts_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvAccounts.PageIndex = e.NewPageIndex;
            BindAccountsGrid();
        }

        private void ShowMsg(string msg, bool isError)
        {
            lblMsg.Visible = true;
            lblMsg.Text = (isError ? "✖ " : "✔ ") + msg;
            lblMsg.CssClass = "alert-msg " + (isError ? "alert-error" : "alert-success");
        }
    }
}
