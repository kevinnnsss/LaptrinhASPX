<%@ Page Language="C#" MasterPageFile="~/Site.Master" Title="So sánh đồng hồ | KevLouis" %>
<%@ Assembly Name="System.Data.Linq, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089" %>
<%@ Import Namespace="BCBTL" %>
<%@ Import Namespace="System.Linq" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<section class="kl">
<h1>So sánh đồng hồ</h1>
<% using(var db=CustomerTools.OpenStore()){
var items=(from p in db.PageItems join pr in db.ProductPrices on p.ID_P equals pr.ID_P
where p.ItemType==1 && p.Hide==false orderby p.Title
select new {p.ID_P,p.Title,p.Image,p.Sumary,p.Contents,p.Gender,pr.Price,pr.StockQuantity}).ToList();
var ids=(Request.QueryString["ids"]??"").Split(',').Distinct().Where(x=>items.Any(i=>i.ID_P.ToString()==x)).Take(3).ToList();
%>
<p>Chọn tối đa 3 mẫu để đối chiếu. Bạn có thể sao chép địa chỉ trang để chia sẻ bảng này.</p>
<% if(ids.Count<3){ %>
<label>Thêm mẫu đồng hồ
<select onchange="if(this.value)location.href='Compare.aspx?ids=<%= string.Join(",",ids) %><%=ids.Count>0?",":""%>'+this.value">
<option value="">Chọn sản phẩm…</option>
<% foreach(var i in items.Where(x=>!ids.Contains(x.ID_P.ToString()))){ %>
<option value="<%= i.ID_P %>"><%: i.Title %></option><% } %>
</select></label>
<% } %>
<div class="compare">
<% foreach(var id in ids){ var w=items.First(x=>x.ID_P.ToString()==id); %>
<article class="box">
<a href="Compare.aspx?ids=<%=string.Join(",",ids.Where(x=>x!=id))%>">Bỏ mẫu ×</a>
<a href="ProductDetail.aspx?id=<%=id%>"><img alt="" src="Assets/images/products/<%: w.Image %>"/><h3><%: w.Title %></h3></a>
<div class="pair">Giá bán <b><%: string.Format("{0:N0}",w.Price) %> ₫</b></div>
<div class="pair">Đường kính <b><%: WatchSpecHelper.FormatDiameter(WatchSpecHelper.ExtractDiameterMm(w.Title,w.Sumary,w.Contents,w.Gender)) %></b></div>
<div class="pair">Đối tượng <b><%: w.Gender==1?"Nam":w.Gender==2?"Nữ":"Unisex" %></b></div>
<div class="pair">Tình trạng <b><%: w.StockQuantity>0?"Còn hàng":"Hết hàng" %></b></div>
<a href="ProductDetail.aspx?id=<%=id%>">Xem chi tiết →</a>
</article>
<% } %>
</div>
<% } %>
</section>
</asp:Content>
