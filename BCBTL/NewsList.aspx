<%@ Page Title="Tin Tức & Đánh Giá" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="NewsList.aspx.cs" Inherits="BCBTL.NewsList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <!-- BREADCRUMB -->
        <div class="breadcrumb-wrap">
            <div class="breadcrumb-list">
                <span class="breadcrumb-item"><a href="Default.aspx">Trang chủ</a></span>
                <span class="breadcrumb-separator">/</span>
                <span class="breadcrumb-item active">Tin tức & Đánh giá</span>
            </div>
        </div>

        <div class="catalog-banner">
            <span class="section-eyebrow" style="color:var(--gold-light);">Horology Journal</span>
            <h2>TẠP CHÍ &amp; KIẾN THỨC ĐỒNG HỒ</h2>
            <p>Khám phá thế giới thời gian cùng các chuyên gia KevLouis. Cập nhật xu hướng đồng hồ mới nhất, mẹo phân biệt thật giả và cẩm nang sử dụng, bảo dưỡng chuẩn Thụy Sĩ.</p>
        </div>

        <div class="journal-grid" style="margin-bottom: 44px;">
            <asp:Repeater ID="rptNews" runat="server">
                <ItemTemplate>
                    <div class="journal-card">
                        <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>'>
                            <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "news_phanbiet.jpg" : Eval("Image"))) %>' 
                                 alt='<%# Eval("Title") %>' style="width:100%; height:220px; object-fit:cover;" />
                        </a>
                        <div style="padding:22px; flex:1; display:flex; flex-direction:column;">
                            <span style="font-size:11px; color:var(--gold-dark); font-weight:700; text-transform:uppercase; letter-spacing:0.1em; margin-bottom:6px;">
                                <%# string.Format("{0:dd/MM/yyyy}", Eval("CreaDate")) %> &bull; Tác giả: <%# Eval("UserAdd") ?? "KevLouis" %>
                            </span>
                            <h3 style="font-family:var(--font-serif); font-size:21px; font-weight:700; margin-bottom:10px; line-height:1.3;">
                                <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' style="color:var(--obsidian);">
                                    <%# Eval("Title") %>
                                </a>
                            </h3>
                            <p style="font-size:13px; color:var(--gray-text); line-height:1.7; margin-bottom:16px;">
                                <%# Eval("Sumary") %>
                            </p>
                            <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' style="color:var(--obsidian); font-weight:700; font-size:12px; text-transform:uppercase; letter-spacing:0.08em; margin-top:auto;">
                                Đọc toàn bộ bài viết &rarr;
                            </a>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>
