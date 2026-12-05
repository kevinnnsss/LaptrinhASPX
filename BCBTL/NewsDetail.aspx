<%@ Page Title="Chi Tiết Bài Viết" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="NewsDetail.aspx.cs" Inherits="BCBTL.NewsDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <!-- BREADCRUMB -->
        <div class="breadcrumb-wrap">
            <div class="breadcrumb-list">
                <span class="breadcrumb-item"><a href="Default.aspx">Trang chủ</a></span>
                <span class="breadcrumb-separator">/</span>
                <span class="breadcrumb-item"><a href="NewsList.aspx">Tin tức &amp; Tạp chí</a></span>
                <span class="breadcrumb-separator">/</span>
                <span class="breadcrumb-item active">
                    <asp:Literal ID="litBreadcrumbTitle" runat="server"></asp:Literal>
                </span>
            </div>
        </div>

        <asp:Panel ID="pnlContent" runat="server">
            <div class="article-layout">
                <!-- CỘT TRÁI: BÀI BÁO CHUYÊN SÂU -->
                <article class="article-main-card">
                    <span class="section-eyebrow">Horology Journal &bull; Cẩm Nang Kiểm Định</span>
                    <h1 style="font-family:var(--font-serif); font-size:36px; font-weight:700; color:var(--obsidian); line-height:1.2; margin:8px 0 14px;">
                        <asp:Literal ID="litTitle" runat="server"></asp:Literal>
                    </h1>

                    <div class="article-meta-bar">
                        <span class="article-meta-pill">Kiến thức Chuyên gia</span>
                        <span>Ngày đăng: <b><asp:Literal ID="litDate" runat="server"></asp:Literal></b></span>
                        <span>&bull;</span>
                        <span>Biên tập: <b><asp:Literal ID="litAuthor" runat="server"></asp:Literal></b></span>
                        <span>&bull;</span>
                        <span>Thời gian đọc: ~6 phút</span>
                    </div>

                    <div class="article-lead-box">
                        <asp:Literal ID="litSummary" runat="server"></asp:Literal>
                    </div>

                    <figure class="article-hero-figure">
                        <asp:Image ID="imgArticle" runat="server" />
                        <figcaption class="article-hero-caption">
                            Infographic hướng dẫn kiểm định đồng hồ chính hãng theo quy chuẩn kỹ thuật tại KevLouis Watch
                        </figcaption>
                    </figure>

                    <div class="article-body">
                        <asp:Literal ID="litContents" runat="server"></asp:Literal>
                    </div>

                    <div style="margin-top:36px; padding-top:20px; border-top:1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                        <a href="NewsList.aspx" class="btn-view-detail" style="padding:11px 22px;">
                            &larr; Quay lại Tạp chí &amp; Tin tức
                        </a>
                        <a href="ProductList.aspx" class="btn-gold-cta" style="padding:11px 24px;">
                            Khám phá Đồng hồ Chính hãng &rarr;
                        </a>
                    </div>
                </article>

                <!-- CỘT PHẢI: SIDEBAR CHUYÊN GIA & LIÊN KẾT BÁO CHÍ -->
                <aside class="article-sidebar">
                    <div class="article-side-card dark-card">
                        <h3 class="article-side-title">Kiểm Định Miễn Phí Tại KevLouis</h3>
                        <p style="font-size:12.5px; color:#C8C3B8; line-height:1.7; margin-bottom:14px;">
                            Quý khách có thể mang đồng hồ tới trực tiếp 4 Boutique KevLouis để chuyên gia đo sai số bằng máy <b style="color:#E5C98B;">Witschi Thụy Sĩ</b> và kiểm tra độ kín nước miễn phí.
                        </p>
                        <ul style="list-style:none; font-size:12px; color:#E8E4DC; line-height:1.9; margin-bottom:16px;">
                            <li>&#10004; Cam kết 100% chính hãng</li>
                            <li>&#10004; Đền gấp 10 lần nếu phát hiện giả</li>
                            <li>&#10004; Bảo hành 05 năm Red Guarantee</li>
                        </ul>
                        <a href="Contact.aspx" class="btn-gold-cta" style="width:100%;">Đặt Lịch Tư Vấn</a>
                    </div>

                    <div class="article-side-card">
                        <h3 class="article-side-title">Đọc Thêm Trên Báo Chí Quốc Tế</h3>
                        <ul class="article-side-links">
                            <li><a href="https://www.hodinkee.com/" target="_blank" rel="noopener noreferrer"><span>Hodinkee Magazine</span><span>&#8599;</span></a></li>
                            <li><a href="https://monochrome-watches.com/" target="_blank" rel="noopener noreferrer"><span>Monochrome Watches</span><span>&#8599;</span></a></li>
                            <li><a href="https://www.fratellowatches.com/" target="_blank" rel="noopener noreferrer"><span>Fratello Watches</span><span>&#8599;</span></a></li>
                            <li><a href="https://donghohaitrieu.com/tin-tuc" target="_blank" rel="noopener noreferrer"><span>Hải Triều News (VN)</span><span>&#8599;</span></a></li>
                            <li><a href="https://galle.vn/tin-tuc.html" target="_blank" rel="noopener noreferrer"><span>Galle Watch (VN)</span><span>&#8599;</span></a></li>
                            <li><a href="https://www.rolex.com/vi" target="_blank" rel="noopener noreferrer"><span>Rolex Official (VN)</span><span>&#8599;</span></a></li>
                        </ul>
                    </div>

                    <div class="article-side-card">
                        <h3 class="article-side-title">Thương Hiệu Nổi Bật</h3>
                        <ul class="article-side-links">
                            <li><a href="ProductList.aspx?idmn=10"><span>Rolex Thụy Sĩ</span><span>&rarr;</span></a></li>
                            <li><a href="ProductList.aspx?idmn=8"><span>Seiko Nhật Bản</span><span>&rarr;</span></a></li>
                            <li><a href="ProductList.aspx?idmn=9"><span>Citizen Eco-Drive</span><span>&rarr;</span></a></li>
                            <li><a href="ProductList.aspx?idmn=7"><span>Casio Edifice &amp; G-Shock</span><span>&rarr;</span></a></li>
                        </ul>
                    </div>
                </aside>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlNotFound" runat="server" Visible="false" CssClass="empty-results">
            <h3>Không tìm thấy bài viết</h3>
            <p>Bài viết bạn tìm kiếm không tồn tại hoặc đã bị ẩn.</p>
            <a href="NewsList.aspx" class="btn-add-cart" style="display:inline-block; padding:10px 20px;">Quay lại danh mục tin tức</a>
        </asp:Panel>
    </div>
</asp:Content>
