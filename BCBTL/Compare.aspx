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
<% if(ids.Count>0){
var watches=ids.Select(id=>items.Single(i=>i.ID_P.ToString()==id)).ToList();
var specs=new System.Collections.Generic.Dictionary<string,string[]>{
 {"MTP-1374D-1AV",new[]{"Quartz","Pin SR927SW · khoảng 3 năm","11,1 mm","124 g","Kính khoáng","Mạ ion","Thép không gỉ","5 bar","Lịch thứ, ngày và mặt phụ 24 giờ"}},
 {"SPB121J1",new[]{"Cơ tự động 6R35 · lên cót tay","Khoảng 70 giờ","13,2 mm","87 g","Sapphire có kính lúp lịch","Thép không gỉ","Da bê","20 bar","Lịch ngày, vòng la bàn xoay, dừng kim giây"}},
 {"EFR-539D",new[]{"Chronograph","","","","Kính khoáng","Thép không gỉ 316L","Thép không gỉ","","Bấm giờ thể thao"}},
 {"GA-2100-1A1",new[]{"","","11,8 mm","","","Gia cường sợi carbon","","200 m","Chống va đập"}},
 {"BGA-280",new[]{"","","","","","","","","Chống va đập, bấm giờ"}},
 {"SRPD55K1",new[]{"Cơ tự động 4R36","41 giờ","","","","","","","Vành xoay một chiều, dạ quang LumiBrite"}},
 {"Presage Cocktail Time",new[]{"Cơ tự động · lên cót tay","","","","Kính vòm","","","","Dừng kim giây"}},
 {"BM7100-59E",new[]{"Eco-Drive","Sạc bằng ánh sáng","","","Sapphire","","","",""}},
 {"EM0500",new[]{"Eco-Drive","Sạc bằng ánh sáng","","","","","","","Mặt xà cừ, đính pha lê"}},
 {"126610LN",new[]{"Calibre 3235","","","","","Oystersteel","","","Vành gốm Cerachrom"}},
 {"M126234",new[]{"","","","","","","Jubilee 5 mắt","","Vành khía vàng trắng"}},
 {"LTP-V007L-7B1",new[]{"","","","","","Thép","Da","","Vỏ chữ nhật, số La Mã"}},
 {"NJ0150-81Z",new[]{"Cơ tự động 8210","40 giờ","","","Sapphire","","Thép tích hợp","","Mặt số vàng"}},
 {"SSVR131",new[]{"Solar","Sạc bằng ánh sáng","","","Sapphire","","","","Vỏ tonneau, mặt xà cừ"}},
 {"SBGA211",new[]{"Spring Drive","","","","","Titan","","","Kim giây trôi, hoàn thiện Zaratsu"}},
 {"M279171",new[]{"Calibre 2236","","","","","Oystersteel và vàng Everose 18K","Jubilee 5 mắt","","Vành khía Everose"}},
 {"126715CHNR",new[]{"Calibre 3285","70 giờ","","","","Vàng Everose 18K","","","Hai múi giờ, vành gốm Cerachrom"}},
 {"228238",new[]{"Calibre 3255","","","","","Vàng 18K","President 3 mắt","","Hiển thị thứ tại vị trí 12 giờ"}},
 {"116595RBOW",new[]{"Chronograph 4130","","","","","Vàng hồng 18K","","","Vành đính 36 viên sapphire"}}
};
var labels=new[]{"Mã cửa hàng","Đối tượng","Tình trạng","Đường kính / chiều rộng","Bộ máy","Trữ cót / nguồn điện","Độ dày","Trọng lượng","Mặt kính","Vỏ / hoàn thiện","Dây đeo","Chống nước","Đặc điểm nổi bật","Mô tả của cửa hàng"};
var data=watches.Select(w=>{
 var key=specs.Keys.FirstOrDefault(k=>w.Title.IndexOf(k,StringComparison.OrdinalIgnoreCase)>=0);
 var summary=System.Text.RegularExpressions.Regex.Replace(w.Sumary??"","<[^>]+>"," ").Trim();
 return new[]{"W"+w.ID_P.ToString("D5"),w.Gender==1?"Nam":w.Gender==2?"Nữ":"Unisex",
 w.StockQuantity>0?"Còn hàng":"Hết hàng",
 WatchSpecHelper.FormatDiameter(WatchSpecHelper.ExtractDiameterMm(w.Title,w.Sumary,w.Contents,w.Gender))}
 .Concat(key==null?new string[9]:specs[key]).Concat(new[]{summary}).ToArray();
}).ToList();
%>
<% if(ids.Count>1){ %>
<label class="diff"><input type="checkbox" onchange="document.getElementById('watchSpecs').classList.toggle('differences',this.checked)"/> Chỉ hiện các điểm khác nhau</label>
<% } %>
<div class="spec-scroll" tabindex="0" aria-label="Bảng so sánh đồng hồ">
<table id="watchSpecs" style="min-width:<%=150+ids.Count*230%>px">
<thead><tr><th scope="col">Sản phẩm</th>
<% foreach(var w in watches){ %>
<th scope="col">
<a class="remove" href="Compare.aspx?ids=<%=string.Join(",",ids.Where(x=>x!=w.ID_P.ToString()))%>">Bỏ mẫu ×</a>
<a href="ProductDetail.aspx?id=<%=w.ID_P%>"><img alt="" src="Assets/images/products/<%:w.Image%>"/><%:w.Title%></a>
</th><% } %></tr></thead>
<tbody>
<tr class="price"><th scope="row">Giá bán</th>
<% foreach(var w in watches){ %><td><%:w.Price.ToString("N0",System.Globalization.CultureInfo.GetCultureInfo("vi-VN"))%> ₫</td><% } %></tr>
<% for(int i=0;i<labels.Length;i++){
var values=data.Select(d=>d[i]).ToList();
if(values.All(string.IsNullOrWhiteSpace))continue;
var same=values.Distinct().Count()==1;
%>
<tr class="<%=same?"same":""%>"><th scope="row"><%:labels[i]%></th>
<% foreach(var v in values){ %><td><% if(string.IsNullOrWhiteSpace(v)){ %><small>Chưa cập nhật</small><% }else{ %><%:v%><% } %></td><% } %></tr>
<% } %>
<tr><th scope="row">Sản phẩm</th><% foreach(var w in watches){ %>
<td><a href="ProductDetail.aspx?id=<%=w.ID_P%>">Xem chi tiết →</a></td><% } %></tr>
</tbody></table></div>
<% } } %>
</section>
</asp:Content>