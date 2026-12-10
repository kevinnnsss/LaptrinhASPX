using System;
using System.IO;
using System.Linq;
using System.Web.UI;

namespace BCBTL.Admin
{
    public partial class AdminMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Kiểm tra phân quyền bảo mật (Security Gatekeeper)
            if (Session["AdminUser"] == null && (Session["Username"] == null || Convert.ToInt32(Session["Permission"]) != 1))
            {
                Response.Redirect("~/Login.aspx?returnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }

            if (!IsPostBack)
            {
                string displayName = Session["Fullname"]?.ToString() ?? Session["AdminUser"]?.ToString() ?? Session["Username"]?.ToString() ?? "Quản Trị Viên";
                litAdminName.Text = Server.HtmlEncode(displayName);
                LoadSidebarBadges();
            }
        }

        private void LoadSidebarBadges()
        {
            try
            {
                using (var db = DbContextHelper.GetContext())
                {
                    litNavProducts.Text = db.PageItems.Count(p => p.ItemType == 1 && p.Hide == false).ToString("N0");
                    litNavMenus.Text = db.Menus.Count(m => m.Hide == false).ToString("N0");
                    litNavOrders.Text = db.Orders.Count().ToString("N0");

                    bool hasLowStock = (from p in db.PageItems
                                        join pr in db.ProductPrices on p.ID_P equals pr.ID_P
                                        where p.ItemType == 1 && p.Hide == false && pr.StockQuantity <= 5
                                        select p.ID_P).Any();
                    phLowStockDot.Visible = hasLowStock;
                }
            }
            catch
            {
                // Giữ an toàn hiển thị nếu DB tạm gián đoạn
            }
        }

        public string GetNavActiveClass(string pageFileName)
        {
            string currentFile = Path.GetFileName(Request.Path ?? string.Empty);
            return string.Equals(currentFile, pageFileName, StringComparison.OrdinalIgnoreCase) ? "active" : string.Empty;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Remove("AdminUser");
            Session.Remove("Username");
            Session.Remove("Fullname");
            Session.Remove("Permission");
            Response.Redirect("~/Login.aspx");
        }
    }
}
