<%@ Page Language="C#" MasterPageFile="~/Site.Master" Title="Lịch sử mua hàng | KevLouis" %>
<%@ Assembly Name="System.Data.Linq, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089" %>
<%@ Import Namespace="BCBTL" %>
<%@ Import Namespace="System.Linq" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<section class="kl">
<h1>Lịch sử mua hàng</h1>
<% var username = Session["Username"] as string;
if (string.IsNullOrEmpty(username)) { %>
<a href="Login.aspx">Đăng nhập để xem đơn hàng</a>
<% } else {
Response.Cache.SetNoStore();
using (var db = CustomerTools.OpenStore()) {
var orders = db.Orders.Where(o=>o.Username==username).OrderByDescending(o=>o.OrderID);
int n;
int.TryParse(Request.QueryString["page"],out n);
int pages = Math.Max(1,(orders.Count()+9)/10);
n = Math.Min(pages,Math.Max(1,n));
var batch = orders.Skip((n-1)*10).Take(10).ToList();
if(batch.Count==0){ %><p>Bạn chưa có đơn hàng nào khi đăng nhập. <a href="ProductList.aspx">Xem bộ sưu tập</a></p><% }
var ids=batch.Select(o=>o.OrderID).ToArray();
var lines=(from d in db.OrderDetails where ids.Contains(d.OrderID)
join p in db.PageItems on d.ID_P equals p.ID_P into matches
from item in matches.DefaultIfEmpty()
select new {d.OrderID,d.Quantity,d.LineTotal,item.Title}).ToLookup(x=>x.OrderID);
foreach(var order in batch){ %>
<article class="box">
<b>Đơn #<%: order.OrderID %> · <%: order.OrderDate.ToString("dd/MM/yyyy HH:mm") %></b>
<p><%: order.Status %></p>
<% foreach(var line in lines[order.OrderID]){ %>
<div class="pair"><span><%: line.Title ?? "Sản phẩm đã ngừng bán" %> × <%: line.Quantity %></span><span><%: string.Format("{0:N0}",line.LineTotal) %> ₫</span></div>
<% } %>
<div class="pair"><b>Tổng thanh toán</b><b><%: string.Format("{0:N0}",order.TotalAmount) %> ₫</b></div>
</article>
<% } if(n>1){ %><a href="?page=<%=n-1%>">← Trang trước</a> <% } if(n<pages){ %><a href="?page=<%=n+1%>">Trang sau →</a><% }
} } %>
</section>
</asp:Content>
