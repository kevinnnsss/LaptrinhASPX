<%@ Control Language="C#" AutoEventWireup="true" %>
<%@ Import Namespace="BCBTL" %>
<%@ Import Namespace="System.Data" %>
<script runat="server">
int product;
string user;
protected void Page_Load(object sender, EventArgs e)
{
    int.TryParse(Request.QueryString["id"],out product);
    user=Session["Username"] as string;
    editor.Visible=!string.IsNullOrEmpty(user);
}
protected void SaveReview(object sender, EventArgs e)
{
    var body=comment.Text.Trim();
    int score;
    if(string.IsNullOrEmpty(user) || body.Length<1 || body.Length>1000 ||
        !int.TryParse(stars.SelectedValue,out score) || score<1 || score>5){
        feedback.Text="Chọn số sao và nhập từ 1 đến 1.000 ký tự."; return;
    }
    try {
    CustomerTools.Query(@"
      SET XACT_ABORT ON;
      BEGIN TRAN;
      IF EXISTS(SELECT 1 FROM dbo.PageItems WHERE ID_P=@p0 AND ItemType=1 AND Hide=0)
      BEGIN
        UPDATE dbo.WatchReviews WITH(UPDLOCK,SERIALIZABLE)
        SET Stars=@p2,Body=@p3,Updated=SYSUTCDATETIME() WHERE ProductId=@p0 AND Username=@p1;
        IF @@ROWCOUNT=0 INSERT dbo.WatchReviews(ProductId,Username,Stars,Body) VALUES(@p0,@p1,@p2,@p3);
      END
      COMMIT;", product,user,score,body);
    feedback.Text="Đã lưu đánh giá của bạn.";
    } catch(System.Data.SqlClient.SqlException) {
        feedback.Text="Chưa lưu được đánh giá. Vui lòng thử lại sau.";
    }
}
protected void Page_PreRender(object sender, EventArgs e)
{
    if(product<=0 || !Parent.FindControl("pnlProductDetail").Visible) { Visible=false; return; }
    try {
        var rows=CustomerTools.Query(@"SELECT TOP 30 Stars,Body,Updated,
        CASE WHEN Username=@p1 THEN 1 ELSE 0 END AS Mine,
        COUNT(*) OVER() AS Total, AVG(CAST(Stars AS decimal(5,2))) OVER() AS Rating
        FROM dbo.WatchReviews WHERE ProductId=@p0 ORDER BY Mine DESC, Updated DESC",product,user??"");
        summary.Text=rows.Rows.Count==0 ? "Chưa có đánh giá" :
            string.Format("{0:0.0}/5 · {1} đánh giá",rows.Rows[0]["Rating"],rows.Rows[0]["Total"]);
        if(!IsPostBack && rows.Rows.Count>0 && (int)rows.Rows[0]["Mine"]==1){
            comment.Text=(string)rows.Rows[0]["Body"];
            stars.SelectedValue=rows.Rows[0]["Stars"].ToString();
        }
        reviews.DataSource=rows;
        reviews.DataBind();
    } catch(System.Data.SqlClient.SqlException) {
        editor.Visible=false;
        summary.Text="Tạm thời chưa tải được đánh giá.";
    }
}
</script>
<section class="kl" id="reviews">
<h2>Đánh giá sản phẩm</h2>
<p><asp:Literal ID="summary" runat="server"/></p>
<% if(string.IsNullOrEmpty(user)){ %><a href="Login.aspx">Đăng nhập để viết đánh giá</a><% } %>
<asp:Panel runat="server" ID="editor" CssClass="box">
<label>Số sao<asp:DropDownList runat="server" ID="stars">
<asp:ListItem Value="5">★★★★★</asp:ListItem><asp:ListItem Value="4">★★★★</asp:ListItem>
<asp:ListItem Value="3">★★★</asp:ListItem><asp:ListItem Value="2">★★</asp:ListItem>
<asp:ListItem Value="1">★</asp:ListItem></asp:DropDownList></label>
<label>Nhận xét của bạn<asp:TextBox runat="server" ID="comment" TextMode="MultiLine" Rows="3" maxlength="1000"/></label>
<asp:Button runat="server" Text="Lưu đánh giá" OnClick="SaveReview" CausesValidation="false"/>
<asp:Literal runat="server" ID="feedback"/>
</asp:Panel>
<asp:Repeater ID="reviews" runat="server"><ItemTemplate>
<article class="box"><b><%# (int)Eval("Mine")==1?"Bạn":"Thành viên" %> · <%# new string('★',Convert.ToInt32(Eval("Stars"))) %></b>
 · <%# ((DateTime)Eval("Updated")).AddHours(7).ToString("dd/MM/yyyy") %>
<p><%#: Eval("Body") %></p></article>
</ItemTemplate></asp:Repeater>
</section>
