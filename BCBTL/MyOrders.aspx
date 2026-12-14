<%@ Page Language="C#" MasterPageFile="~/Site.Master" Title="Lịch sử mua hàng | KevLouis" %>
<%@ Assembly Name="System.Data.Linq, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089" %>
<%@ Import Namespace="BCBTL" %>
<%@ Import Namespace="System.Linq" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<section class="kl order-history">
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
orderby d.DetailID
select new {d.OrderID,d.ID_P,d.Quantity,d.UnitPrice,d.LineTotal,item.Title,item.Image,item.Hide}).ToLookup(x=>x.OrderID);
var currency = System.Globalization.CultureInfo.GetCultureInfo("vi-VN");
Func<decimal,string> money = amount => amount.ToString("N0", currency) + " ₫";
foreach(var order in batch){
    var orderLines = lines[order.OrderID];
    var subtotal = orderLines.Sum(line => line.LineTotal ?? line.UnitPrice * line.Quantity);
    var adjustment = order.TotalAmount - subtotal;
%>
<article class="order-card">
    <header class="order-header">
        <div>
            <h2>Đơn hàng #<%: order.OrderID %></h2>
            <time datetime="<%: order.OrderDate.ToString("s") %>"><%: order.OrderDate.ToString("dd/MM/yyyy · HH:mm") %></time>
        </div>
        <span class="order-status" data-status="<%: order.Status %>"><%: order.Status %></span>
    </header>
    <ul class="order-items">
    <% foreach(var line in orderLines){
           var title = line.Title ?? "Sản phẩm đã ngừng bán";
           var image = string.IsNullOrWhiteSpace(line.Image) ? "default-watch.jpg" : Uri.EscapeDataString(line.Image);
    %>
        <li class="order-item">
            <img width="84" height="84" loading="lazy" src="Assets/images/products/<%: image %>"
                 alt="" onerror="this.onerror=null;this.src='Assets/images/products/default-watch.jpg';" />
            <div>
                <% if(line.Title != null && line.Hide == false){ %>
                <a class="order-product" href="ProductDetail.aspx?id=<%: line.ID_P %>"><%: title %></a>
                <% } else { %><strong><%: title %></strong><% } %>
                <div class="order-meta"><%: money(line.UnitPrice) %> × <%: line.Quantity %></div>
            </div>
            <strong class="order-amount"><%: money(line.LineTotal ?? line.UnitPrice * line.Quantity) %></strong>
        </li>
    <% } %>
    </ul>
    <div class="order-footer">
        <details class="order-delivery">
            <summary>Thông tin giao hàng</summary>
            <p><strong><%: order.CustomerName %></strong><br /><%: order.CustomerPhone %><br /><%: order.DeliveryAddress %></p>
        </details>
        <dl class="order-totals">
            <% if(orderLines.Any() && adjustment != 0){ %>
            <div><dt>Tạm tính</dt><dd><%: money(subtotal) %></dd></div>
            <div><dt>Điều chỉnh đơn hàng</dt><dd><%: (adjustment < 0 ? "−" : "+") + money(Math.Abs(adjustment)) %></dd></div>
            <% } %>
            <div class="order-total"><dt>Tổng thanh toán</dt><dd><%: money(order.TotalAmount) %></dd></div>
        </dl>
    </div>
</article>
<% } if(n>1){ %><a href="?page=<%=n-1%>">← Trang trước</a> <% } if(n<pages){ %><a href="?page=<%=n+1%>">Trang sau →</a><% }
} } %>
</section>
</asp:Content>
