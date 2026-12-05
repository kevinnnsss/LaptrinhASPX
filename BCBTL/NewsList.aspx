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
                <span class="breadcrumb-item active">Tin tức &amp; Tạp chí đồng hồ</span>
            </div>
        </div>

        <!-- HEADER BANNER -->
        <div class="catalog-banner">
            <span class="section-eyebrow" style="color:var(--gold-light);">Horology Journal &amp; Global Press</span>
            <h2>TẠP CHÍ &amp; TIN TỨC ĐỒNG HỒ THẾ GIỚI</h2>
            <p>Tổng hợp bài viết chuyên sâu từ đội ngũ KevLouis cùng 17 liên kết trực tiếp tới những tạp chí, trang tin tức đồng hồ và phòng báo chí chính hãng uy tín nhất toàn cầu.</p>
        </div>

        <!-- PHẦN 1: BÀI VIẾT TỪ CSDL KEVLOUIS (ITEMTYPE = 2) -->
        <div class="ext-news-header">
            <div>
                <span class="section-eyebrow">KevLouis Editorial</span>
                <h3 class="section-title" style="font-size:26px;">Cẩm Nang Chuyên Gia KevLouis</h3>
            </div>
        </div>

        <div class="journal-featured-list">
            <asp:Repeater ID="rptNews" runat="server">
                <ItemTemplate>
                    <div class="journal-featured-card">
                        <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' class="journal-thumb-poster">
                            <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "news_phanbiet.jpg" : Eval("Image"))) %>'
                                 alt='<%# Eval("Title") %>' />
                        </a>
                        <div style="padding:26px 28px; display:flex; flex-direction:column; justify-content:center;">
                            <span style="font-size:11px; color:var(--gold-dark); font-weight:800; text-transform:uppercase; letter-spacing:0.12em; margin-bottom:8px;">
                                <%# string.Format("{0:dd/MM/yyyy}", Eval("CreaDate")) %> &bull; Tác giả: <%# Eval("UserAdd") ?? "Ban Biên Tập KevLouis" %>
                            </span>
                            <h3 style="font-family:var(--font-serif); font-size:26px; font-weight:700; margin-bottom:10px; line-height:1.25;">
                                <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' style="color:var(--obsidian);">
                                    <%# Eval("Title") %>
                                </a>
                            </h3>
                            <p style="font-size:13.5px; color:var(--gray-text); line-height:1.7; margin-bottom:18px;">
                                <%# Eval("Sumary") %>
                            </p>
                            <div>
                                <a href='<%# "NewsDetail.aspx?id=" + Eval("ID_P") %>' class="btn-view-detail" style="padding:10px 20px;">
                                    Đọc toàn bộ bài viết &rarr;
                                </a>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <!-- PHẦN 2: 17 LIÊN KẾT TRỰC TIẾP TỚI CÁC TRANG TIN TỨC ĐỒNG HỒ UY TÍN -->
        <div class="ext-news-header">
            <div>
                <span class="section-eyebrow">Global Horology Press &amp; Official Newsrooms</span>
                <h3 class="section-title" style="font-size:28px;">17 Kênh Tin Tức &amp; Tạp Chí Đồng Hồ Uy Tín</h3>
            </div>
            <div class="ext-news-tabs" id="extNewsTabs">
                <button type="button" class="ext-tab-btn active" onclick="filterExtNews('all', this)">Tất cả (17)</button>
                <button type="button" class="ext-tab-btn" onclick="filterExtNews('intl', this)">Tạp chí Quốc tế (9)</button>
                <button type="button" class="ext-tab-btn" onclick="filterExtNews('vn', this)">Tin tức Việt Nam (3)</button>
                <button type="button" class="ext-tab-btn" onclick="filterExtNews('brand', this)">Hãng Chính Thức (5)</button>
            </div>
        </div>

        <div class="ext-news-grid" id="extNewsGrid">
            <!-- 1. HODINKEE -->
            <a href="https://www.hodinkee.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">01 &bull; HODINKEE</span>
                    <span class="ext-lang-tag">English &bull; New York</span>
                </div>
                <h4 class="ext-news-title">Tạp Chí Đồng Hồ Lớn Nhất Thế Giới</h4>
                <p class="ext-news-desc">Cập nhật nóng hổi các mẫu đồng hồ mới từ Geneva, đánh giá chuyên sâu Rolex, Omega, Seiko và chuyên mục Talking Watches nổi tiếng.</p>
                <div class="ext-news-cta">
                    <span>Mở trang Hodinkee.com</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 2. MONOCHROME WATCHES -->
            <a href="https://monochrome-watches.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">02 &bull; MONOCHROME</span>
                    <span class="ext-lang-tag">English &bull; Europe</span>
                </div>
                <h4 class="ext-news-title">Phân Tích Bộ Máy Cơ &amp; Haute Horlogerie</h4>
                <p class="ext-news-desc">Chuyên sâu về đồng hồ cơ học cao cấp, cơ chế Tourbillon, đồng hồ lặn cổ điển và nghệ thuật chế tác thủ công Thụy Sĩ.</p>
                <div class="ext-news-cta">
                    <span>Mở trang Monochrome</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 3. FRATELLO WATCHES -->
            <a href="https://www.fratellowatches.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">03 &bull; FRATELLO</span>
                    <span class="ext-lang-tag">English &bull; Amsterdam</span>
                </div>
                <h4 class="ext-news-title">Đánh Giá Thực Tế &amp; So Sánh Kinh Điển</h4>
                <p class="ext-news-desc">Nổi tiếng với các bài so sánh trực diện Rolex vs Omega, review chi tiết Seiko Prospex, Presage và kinh nghiệm sưu tầm.</p>
                <div class="ext-news-cta">
                    <span>Mở trang Fratello</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 4. ĐỒNG HỒ HẢI TRIỀU TIN TỨC -->
            <a href="https://donghohaitrieu.com/tin-tuc" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="vn">
                <div class="ext-source-row">
                    <span class="ext-source-badge">04 &bull; HẢI TRIỀU NEWS</span>
                    <span class="ext-lang-tag">Tiếng Việt</span>
                </div>
                <h4 class="ext-news-title">Thư Viện Kiến Thức &amp; Xu Hướng Tại Việt Nam</h4>
                <p class="ext-news-desc">Tổng hợp tin tức thị trường đồng hồ chính hãng, cách nhận biết thật giả, lịch sử thương hiệu và hướng dẫn sử dụng chi tiết.</p>
                <div class="ext-news-cta">
                    <span>Đọc trên Hải Triều</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 5. GALLE WATCH TIN TỨC -->
            <a href="https://galle.vn/tin-tuc.html" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="vn">
                <div class="ext-source-row">
                    <span class="ext-source-badge">05 &bull; GALLE WATCH</span>
                    <span class="ext-lang-tag">Tiếng Việt</span>
                </div>
                <h4 class="ext-news-title">Tin Tức Đồng Hồ Chính Hãng &amp; Cẩm Nang</h4>
                <p class="ext-news-desc">Cập nhật tin tức sự kiện, bộ sưu tập mới từ Thụy Sĩ &amp; Nhật Bản, bí quyết bảo quản máy cơ và chống nước chuẩn xác.</p>
                <div class="ext-news-cta">
                    <span>Đọc trên Galle.vn</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 6. ĐĂNG QUANG WATCH TIN TỨC -->
            <a href="https://www.dangquangwatch.vn/tin-tuc.html" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="vn">
                <div class="ext-source-row">
                    <span class="ext-source-badge">06 &bull; ĐĂNG QUANG</span>
                    <span class="ext-lang-tag">Tiếng Việt</span>
                </div>
                <h4 class="ext-news-title">Bản Tin Thị Trường Đồng Hồ Thụy Sĩ &amp; Đức</h4>
                <p class="ext-news-desc">Chia sẻ kinh nghiệm chọn size mặt đồng hồ theo cổ tay, xu hướng phối đồ cùng đồng hồ cơ và tin tức khuyến mãi chính hãng.</p>
                <div class="ext-news-cta">
                    <span>Đọc trên Đăng Quang</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 7. ABLOGTOWATCH -->
            <a href="https://www.ablogtowatch.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">07 &bull; ABLOGTOWATCH</span>
                    <span class="ext-lang-tag">English &bull; Global</span>
                </div>
                <h4 class="ext-news-title">Trên Tay Đồng Hồ Mới Ra Mắt &amp; Giá Bán</h4>
                <p class="ext-news-desc">Ảnh chụp cận cảnh thực tế, thông số bộ máy chi tiết và bình luận giá niêm yết từ Casio G-Shock đến Rolex, Patek Philippe.</p>
                <div class="ext-news-cta">
                    <span>Mở trang aBlogtoWatch</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 8. WATCHES & WONDERS GENEVA -->
            <a href="https://www.watchesandwonders.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">08 &bull; WATCHES &amp; WONDERS</span>
                    <span class="ext-lang-tag">Geneva &bull; Switzerland</span>
                </div>
                <h4 class="ext-news-title">Triển Lãm Đồng Hồ Xa Xỉ Lớn Nhất Hành Tinh</h4>
                <p class="ext-news-desc">Cổng thông tin chính thức của sự kiện thường niên tại Geneva quy tụ Rolex, Patek Philippe, Cartier và các nhà chế tác đỉnh cao.</p>
                <div class="ext-news-cta">
                    <span>Mở Watches &amp; Wonders</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 9. WORN & WOUND -->
            <a href="https://wornandwound.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">09 &bull; WORN &amp; WOUND</span>
                    <span class="ext-lang-tag">English &bull; Tool Watches</span>
                </div>
                <h4 class="ext-news-title">Chuyên Trang Đồng Hồ Cơ Khí &amp; Tool Watch</h4>
                <p class="ext-news-desc">Đánh giá chi tiết đồng hồ lặn, đồng hồ phi công, Seiko 5, Casio G-Shock và các dòng đồng hồ tầm trung đáng sưu tầm nhất.</p>
                <div class="ext-news-cta">
                    <span>Mở Worn &amp; Wound</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 10. TIME+TIDE WATCHES -->
            <a href="https://timeandtidewatches.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">10 &bull; TIME+TIDE</span>
                    <span class="ext-lang-tag">English &bull; Melbourne / London</span>
                </div>
                <h4 class="ext-news-title">Tạp Chí Phong Cách &amp; Văn Hóa Đồng Hồ Hiện Đại</h4>
                <p class="ext-news-desc">Bài viết sắc sảo về xu hướng mặt số màu sắc, đồng hồ cổ điển kết hợp hiện đại và video review thực tế trên tay.</p>
                <div class="ext-news-cta">
                    <span>Mở Time+Tide Watches</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 11. REVOLUTION WATCH -->
            <a href="https://revolutionwatch.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">11 &bull; REVOLUTION</span>
                    <span class="ext-lang-tag">English &bull; Luxury Press</span>
                </div>
                <h4 class="ext-news-title">Tạp Chí Đồng Hồ Xa Xỉ &amp; Nghệ Nhân Độc Lập</h4>
                <p class="ext-news-desc">Phỏng vấn các bậc thầy chế tác Thụy Sĩ, câu chuyện đằng sau những mẫu Rolex lịch sử và thị trường đấu giá quốc tế.</p>
                <div class="ext-news-cta">
                    <span>Mở Revolution Watch</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 12. QUILL & PAD -->
            <a href="https://quillandpad.com/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="intl">
                <div class="ext-source-row">
                    <span class="ext-source-badge">12 &bull; QUILL &amp; PAD</span>
                    <span class="ext-lang-tag">English &bull; Technical</span>
                </div>
                <h4 class="ext-news-title">Phân Tích Chuyên Sâu Kỹ Thuật Chế Tác Cơ Học</h4>
                <p class="ext-news-desc">Đi sâu vào cấu tạo bộ thoát (escapement), dây tóc silicon, vật liệu mới và những cột mốc sáng tạo trong ngành đồng hồ.</p>
                <div class="ext-news-cta">
                    <span>Mở Quill &amp; Pad</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 13. ROLEX OFFICIAL -->
            <a href="https://www.rolex.com/vi" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="brand">
                <div class="ext-source-row">
                    <span class="ext-source-badge">13 &bull; ROLEX OFFICIAL</span>
                    <span class="ext-lang-tag">Tiếng Việt &bull; Genève</span>
                </div>
                <h4 class="ext-news-title">Thế Giới Rolex Chính Thức (Tiếng Việt)</h4>
                <p class="ext-news-desc">Khám phá các kiệt tác Submariner, Datejust, bộ máy Perpetual Calibre 3235 và câu chuyện chế tác từ trụ sở Geneva.</p>
                <div class="ext-news-cta">
                    <span>Truy cập Rolex.com/vi</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 14. SEIKO GLOBAL NEWS -->
            <a href="https://www.seikowatches.com/global-en/news" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="brand">
                <div class="ext-source-row">
                    <span class="ext-source-badge">14 &bull; SEIKO NEWSROOM</span>
                    <span class="ext-lang-tag">Official &bull; Tokyo</span>
                </div>
                <h4 class="ext-news-title">Thông Cáo Báo Chí Chính Thức Từ Seiko</h4>
                <p class="ext-news-desc">Theo dõi các phiên bản giới hạn Presage Cocktail Time, Seiko 5 Sports và Prospex mới công bố từ Nhật Bản.</p>
                <div class="ext-news-cta">
                    <span>Mở Seiko Newsroom</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 15. GRAND SEIKO NEWS -->
            <a href="https://www.grand-seiko.com/global-en/news" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="brand">
                <div class="ext-source-row">
                    <span class="ext-source-badge">15 &bull; GRAND SEIKO</span>
                    <span class="ext-lang-tag">Official &bull; Spring Drive</span>
                </div>
                <h4 class="ext-news-title">Tin Tức Đỉnh Cao Chế Tác Nhật Bản Grand Seiko</h4>
                <p class="ext-news-desc">Cập nhật bộ máy kim trôi tuyệt đối Spring Drive, Hi-Beat 36.000 vph và nghệ thuật đánh bóng Zaratsu trứ danh.</p>
                <div class="ext-news-cta">
                    <span>Mở Grand Seiko News</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 16. CITIZEN GLOBAL NEWS -->
            <a href="https://www.citizenwatch-global.com/news/index.html" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="brand">
                <div class="ext-source-row">
                    <span class="ext-source-badge">16 &bull; CITIZEN GLOBAL</span>
                    <span class="ext-lang-tag">Official &bull; Eco-Drive</span>
                </div>
                <h4 class="ext-news-title">Tin Tức Công Nghệ Ánh Sáng Citizen Eco-Drive</h4>
                <p class="ext-news-desc">Cập nhật công bố mới nhất từ Citizen về năng lượng ánh sáng, vật liệu Super Titanium và đồng hồ đồng bộ vệ tinh.</p>
                <div class="ext-news-cta">
                    <span>Mở Citizen News</span>
                    <span>&#8599;</span>
                </div>
            </a>

            <!-- 17. CASIO GLOBAL NEWS -->
            <a href="https://www.casio.com/intl/news/" target="_blank" rel="noopener noreferrer" class="ext-news-card" data-cat="brand">
                <div class="ext-source-row">
                    <span class="ext-source-badge">17 &bull; CASIO GLOBAL</span>
                    <span class="ext-lang-tag">Official &bull; G-Shock / Edifice</span>
                </div>
                <h4 class="ext-news-title">Thông Cáo Chính Thức Casio, G-Shock &amp; Edifice</h4>
                <p class="ext-news-desc">Theo dõi các bộ sưu tập hợp tác đặc biệt, cấu trúc vỏ Carbon Core Guard mới và tin tức kỷ niệm từ Casio Tokyo.</p>
                <div class="ext-news-cta">
                    <span>Mở Casio Global News</span>
                    <span>&#8599;</span>
                </div>
            </a>
        </div>
    </div>

    <script type="text/javascript">
        function filterExtNews(category, btnEl) {
            var tabs = document.querySelectorAll('#extNewsTabs .ext-tab-btn');
            for (var i = 0; i < tabs.length; i++) {
                tabs[i].classList.remove('active');
            }
            if (btnEl) {
                btnEl.classList.add('active');
            }

            var cards = document.querySelectorAll('#extNewsGrid .ext-news-card');
            for (var j = 0; j < cards.length; j++) {
                var cat = cards[j].getAttribute('data-cat');
                if (category === 'all' || cat === category) {
                    cards[j].style.display = 'flex';
                } else {
                    cards[j].style.display = 'none';
                }
            }
        }
    </script>
</asp:Content>
