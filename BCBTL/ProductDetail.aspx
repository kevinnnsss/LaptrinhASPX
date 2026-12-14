<%@ Page Title="Chi Tiết Đồng Hồ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ProductDetail.aspx.cs" Inherits="BCBTL.ProductDetail" %>

<%@ Register Src="~/Reviews.ascx" TagPrefix="kl" TagName="Reviews" %><script runat="server">
    protected System.Collections.Generic.List<string> GetGalleryImages()
    {
        var list = new System.Collections.Generic.List<string>();
        int pid = 0;
        if (int.TryParse(Request.QueryString["id"], out pid) && pid > 0)
        {
            if (imgMainProduct != null && !string.IsNullOrEmpty(imgMainProduct.ImageUrl))
            {
                list.Add(imgMainProduct.ImageUrl);
            }
            string folder = Server.MapPath("~/Assets/images/gallery/" + pid);
            if (System.IO.Directory.Exists(folder))
            {
                string[] files = System.IO.Directory.GetFiles(folder);
                System.Array.Sort(files);
                foreach (string file in files)
                {
                    string ext = System.IO.Path.GetExtension(file).ToLower();
                    if (ext == ".jpg" || ext == ".png" || ext == ".jpeg" || ext == ".webp")
                    {
                        list.Add("~/Assets/images/gallery/" + pid + "/" + System.IO.Path.GetFileName(file));
                    }
                }
            }
        }
        return list;
    }
</script>


<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>


<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <!-- 1. DYNAMIC BREADCRUMB -->
        <div class="breadcrumb-wrap">
            <div class="breadcrumb-list">
                <span class="breadcrumb-item"><a href="Default.aspx">Trang chủ</a></span>
                <span class="breadcrumb-separator">/</span>
                <span class="breadcrumb-item">
                    <asp:HyperLink ID="lnkBreadcrumbCategory" runat="server" NavigateUrl="ProductList.aspx">Đồng hồ</asp:HyperLink>
                </span>
                <span class="breadcrumb-separator">/</span>
                <span class="breadcrumb-item active">
                    <asp:Literal ID="litBreadcrumbTitle" runat="server"></asp:Literal>
                </span>
            </div>
        </div>

        <!-- 2. PRODUCT DETAIL MAIN CARD -->
        <asp:Panel ID="pnlProductDetail" runat="server" CssClass="product-detail-wrap">
            <div class="detail-main-grid">
                <!-- CỘT TRÁI: TRÌNH XEM 3D & HÌNH ẢNH THỰC TẾ -->
                <div class="detail-gallery">
                    <div class="detail-view-switcher" role="tablist" aria-label="Chế độ xem sản phẩm">
                        <button type="button" id="btnMode3D" class="view-switch-btn active" onclick="Watch3DViewer.setMode('3d')">
                            <span class="view-switch-dot"></span>
                            <span>Mô Hình 3D (360&deg;)</span>
                        </button>
                        <button type="button" id="btnModePhoto" class="view-switch-btn" onclick="Watch3DViewer.setMode('photo')">
                            <span>&#128444; Ảnh Thực Tế</span>
                        </button>
                    </div>

                    <div class="detail-main-img-wrap">
                        <asp:Literal ID="litBadgeDiscount" runat="server"></asp:Literal>
                        <span class="badge-auth-tag">Chính Hãng 100%</span>

                        <!-- Sân khấu 3D WebGL 360 độ chuẩn theo từng mẫu đồng hồ -->
                        <div id="watch3dStageBox" class="watch3d-product-stage">
                            <canvas id="watch3dProductCanvas"></canvas>
                            <div id="watch3dLoadingBadge" class="w3d-loading-badge">Đang dựng mô hình 3D...</div>
                        </div>

                        <asp:Image ID="imgMainProduct" runat="server" CssClass="detail-main-img" ClientIDMode="Static" style="display:none;" />
                    </div>

                    <!-- GALLERY THUMBNAILS (3D 360° + BỘ SƯU TẬP ẢNH CÁC GÓC CHỤP) -->
                    <div class="detail-gallery-thumbs" id="detailGalleryThumbs">
                        <div id="thumb3dItem" class="thumb-item thumb-3d-badge active" title="Xem mô hình 3D 360 độ" onclick="Watch3DViewer.setMode('3d')">
                            <span class="thumb-3d-cube">&#9672;</span>
                            <span class="thumb-3d-text">3D 360&deg;</span>
                        </div>
                        <% 
                            var galleryImgs = GetGalleryImages();
                            if (galleryImgs != null && galleryImgs.Count > 0)
                            {
                                for (int i = 0; i < galleryImgs.Count; i++)
                                {
                                    string imgUrl = ResolveUrl(galleryImgs[i]);
                        %>
                                    <div class="thumb-item" onclick="switchDetailImage(this, '<%= imgUrl %>')">
                                        <img src="<%= imgUrl %>" alt="Góc chụp <%= i + 1 %>" loading="lazy" />
                                    </div>
                        <% 
                                }
                            }
                        %>
                    </div>

                    <!-- BẢNG ĐIỀU KHIỂN 3D BÊN NGOÀI (DƯỚI 3D 360° & TRÊN THỬ CỔ TAY 3D) -->
                    <div id="w3dControlDock" class="w3d-control-dock">
                        <div class="w3d-dock-meta">
                            <div id="w3dLiveClock" class="w3d-live-clock">&#9201; --:--:--</div>
                            <div class="w3d-drag-badge">Kéo xoay 360&deg; &bull; Cuộn zoom</div>
                            <div class="w3d-face-switch" role="group" aria-label="Chế độ mặt đồng hồ 3D">
                                <button type="button" class="w3d-face-btn active" data-facemode="realtime" onclick="Watch3DViewer.setFaceMode('realtime', this)">Giờ Thực</button>
                                <button type="button" class="w3d-face-btn" data-facemode="photo" onclick="Watch3DViewer.setFaceMode('photo', this)">10:10 Gốc</button>
                            </div>
                        </div>
                        <div class="w3d-toolbar">
                            <div class="w3d-cam-group">
                                <button type="button" class="w3d-cam-btn" onclick="Watch3DViewer.snap('front', this)">Chính diện</button>
                                <button type="button" class="w3d-cam-btn active" onclick="Watch3DViewer.snap('hero', this)">Nghiêng 3D</button>
                                <button type="button" class="w3d-cam-btn" onclick="Watch3DViewer.snap('side', this)">Cạnh núm</button>
                                <button type="button" class="w3d-cam-btn" onclick="Watch3DViewer.snap('back', this)">Mặt đáy</button>
                                <button type="button" class="w3d-cam-btn" onclick="Watch3DViewer.snap('clasp', this)">Dây &amp; Khóa</button>
                            </div>
                            <div class="w3d-tool-group">
                                <span class="w3d-divider" aria-hidden="true"></span>
                                <button type="button" class="w3d-tool-btn" title="Tự động xoay" onclick="Watch3DViewer.toggleRotate(this)">&#10227;</button>
                                <button type="button" class="w3d-tool-btn" title="Toàn màn hình" onclick="Watch3DViewer.toggleFullscreen()">&#9974;</button>
                            </div>
                        </div>
                    </div>

                    <!-- Nút mở Studio Thử Cổ Tay 3D -->
                    <div class="tryon-launch-wrap">
                        <button type="button" id="btnOpenWristTryOn" class="btn-wrist-tryon" onclick="openWristTryOnModal()">
                            <span class="tryon-launch-icon" aria-hidden="true">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9">
                                    <circle cx="12" cy="12" r="6" />
                                    <path d="M12 9v3l2 1.5M9 3h6l1 3.5M9 21h6l1-3.5M9 3L8 6.5M9 21l-1-3.5" />
                                </svg>
                            </span>
                            <span class="tryon-launch-text">
                                <strong id="tryonLaunchTitle">Thử Lên Cổ Tay 3D (Fit Advisor)</strong>
                                <small id="tryonLaunchSub">Đo chu vi tay 14–21 cm &amp; kiểm tra độ vừa vặn theo tỷ lệ thật</small>
                            </span>
                            <span class="tryon-launch-badge">3D LIVE</span>
                        </button>
                    </div>

                    <!-- Cam kết KevLouis -->
                    <div class="detail-commit-box">
                        <div class="detail-commit-title">
                            <span>🛡️</span> Cam Kết Vàng Từ KevLouis
                        </div>
                        <ul class="detail-commit-list">
                            <li>✔ Đền tiền gấp 10 lần nếu phát hiện hàng giả, hàng nhái</li>
                            <li>✔ Bảo hành máy 5 năm độc quyền RED GUARANTEE</li>
                            <li>✔ Miễn phí thay pin trọn đời cho toàn bộ đồng hồ Quartz</li>
                            <li>✔ 1 đổi 1 trong 7 ngày nếu phát sinh lỗi kỹ thuật</li>
                            <li>✔ Miễn phí vận chuyển COD toàn quốc - Kiểm tra trước khi trả tiền</li>
                        </ul>
                    </div>
                </div>

                <!-- CỘT PHẢI: THÔNG TIN CHI TIẾT & ĐẶT MUA -->
                <div class="detail-info">
                    <div class="detail-brand">
                        <asp:Literal ID="litBrandName" runat="server"></asp:Literal>
                    </div>

                    <h1 class="detail-title">
                        <asp:Literal ID="litProductTitle" runat="server"></asp:Literal>
                    </h1>

                    <div class="detail-meta-row">
                        <a class="kl-link" href="Compare.aspx?ids=<%: Server.UrlEncode(Request.QueryString["id"]) %>">So sánh</a> <span>Mã SP: <b><asp:Literal ID="litProductSku" runat="server"></asp:Literal></b></span>
                        <span>•</span>
                        <span>Giới tính: <b><asp:Literal ID="litProductGender" runat="server"></asp:Literal></b></span>
                        <span>•</span>
                        <span>Đường kính mặt: <b class="detail-diameter-highlight"><asp:Literal ID="litProductDiameter" runat="server"></asp:Literal></b></span>
                        <span>•</span>
                        <span>Tình trạng: <asp:Literal ID="litProductStock" runat="server"></asp:Literal></span>
                    </div>

                    <!-- Price Box -->
                    <div class="detail-price-box">
                        <div>
                            <div class="detail-price-current">
                                <asp:Literal ID="litCurrentPrice" runat="server"></asp:Literal>
                            </div>
                            <asp:Literal ID="litOriginalPrice" runat="server"></asp:Literal>
                        </div>
                        <asp:Literal ID="litSavingBadge" runat="server"></asp:Literal>
                    </div>

                    <!-- Summary Description -->
                    <div class="detail-summary">
                        <asp:Literal ID="litSummary" runat="server"></asp:Literal>
                    </div>

                    <!-- Exclusive Gifts Box -->
                    <div class="detail-gifts-box">
                        <div class="gifts-header">
                            <span style="color:var(--gold-dark);">&#10022;</span> Đặc Quyền Thượng Lưu Đi Kèm
                        </div>
                        <ul class="gifts-list">
                            <li>• Tặng gói dịch vụ bảo dưỡng & đánh bóng miễn phí trong 5 năm</li>
                            <li>• Tặng khăn lau đồng hồ chuyên dụng cao cấp microfiber</li>
                            <li>• Tặng voucher 200.000 đ cho lần mua sắm tiếp theo</li>
                            <li>• Hỗ trợ cắt mắt dây kim loại miễn phí tại hệ thống showroom</li>
                        </ul>
                    </div>

                    <!-- Quantity & Action Buttons with AJAX -->
                    <asp:UpdatePanel ID="upOrderActions" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="detail-order-actions">
                                <div style="display:flex; align-items:center; gap:15px;">
                                    <label style="font-weight:700; font-size:13px; text-transform:uppercase;">Số lượng:</label>
                                    <div class="qty-selector">
                                        <button type="button" id="btnQtyMinus" class="qty-btn">-</button>
                                        <asp:TextBox ID="txtQuantity" runat="server" Text="1" CssClass="qty-input" ClientIDMode="Static"></asp:TextBox>
                                        <button type="button" id="btnQtyPlus" class="qty-btn">+</button>
                                    </div>
                                    <span style="font-size:12px; color:#888888;">
                                        (Còn <asp:Literal ID="litAvailableStock" runat="server"></asp:Literal> sản phẩm)
                                    </span>
                                </div>

                                <div class="buttons-row">
                                    <asp:Button ID="btnAddToCart" runat="server" Text="THÊM VÀO GIỎ HÀNG" 
                                        CssClass="btn-detail-cart" OnClick="btnAddToCart_Click" />
                                    <asp:Button ID="btnBuyNow" runat="server" Text="MUA NGAY (GIAO TẬN NƠI)" 
                                        CssClass="btn-detail-buy" OnClick="btnBuyNow_Click" />
                                </div>

                                <asp:Label ID="lblActionMsg" runat="server" Visible="false" 
                                    style="padding:10px 14px; border-radius:4px; font-weight:700; margin-top:8px; display:block;"></asp:Label>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>

                    <!-- Showrooms Available -->
                    <div style="border-top:1px solid #f0f0f0; padding-top:15px; font-size:12px; color:#555555;">
                        <b style="color:var(--dark-color);">Có sẵn tại Showroom:</b>
                        <span>TP. Cao Lãnh, TP. Sa Đéc, Lai Vung (Đồng Tháp), TP. Mỹ Tho</span>
                    </div>
                </div>
            </div>

            <!-- 3. TABS: CONTENTS / SPECS / WARRANTY -->
            <div class="detail-tabs-wrap">
                <ul class="tabs-nav">
                    <li><button type="button" class="tab-nav-btn active" data-tab="tab-desc">Đặc Điểm Nổi Bật</button></li>
                    <li><button type="button" class="tab-nav-btn" data-tab="tab-specs">Thông Số Kỹ Thuật</button></li>
                    <li><button type="button" class="tab-nav-btn" data-tab="tab-warranty">Chính Sách Bảo Hành</button></li>
                </ul>

                <!-- Tab 1: Contents -->
                <div id="tab-desc" class="tab-panel active">
                    <div class="article-content" style="line-height:1.8;">
                        <asp:Literal ID="litContents" runat="server"></asp:Literal>
                    </div>

                    <!-- BỘ SƯU TẬP HÌNH ẢNH THỰC TẾ CHI TIẾT TRONG BÀI VIẾT -->
                    <% 
                        var articleImgs = GetGalleryImages();
                        if (articleImgs != null && articleImgs.Count > 1)
                        {
                    %>
                        <div class="article-gallery-section">
                            <h3 class="article-gallery-title">
                                <span>📸</span> BỘ SƯU TẬP HÌNH ẢNH THỰC TẾ CHI TIẾT SẢN PHẨM
                            </h3>
                            <p class="article-gallery-sub">Hình ảnh chụp thực tế từng góc cạnh và chi tiết tinh xảo của mẫu đồng hồ:</p>
                            <div class="article-gallery-grid">
                                <% 
                                    for (int j = 1; j < articleImgs.Count; j++)
                                    {
                                        string artImgUrl = ResolveUrl(articleImgs[j]);
                                %>
                                    <div class="article-photo-card" onclick="openPhotoModal('<%= artImgUrl %>')">
                                        <div class="article-photo-wrap">
                                            <img src="<%= artImgUrl %>" alt="Góc chụp thực tế <%= j %>" loading="lazy" />
                                            <div class="photo-overlay-zoom"><span>🔍 Phóng to</span></div>
                                        </div>
                                        <div class="article-photo-caption">Góc nhìn chi tiết #<%= j %></div>
                                    </div>
                                <% 
                                    }
                                %>
                            </div>
                        </div>
                    <% 
                        }
                    %>
                </div>

                <!-- Tab 2: Specs -->
                <div id="tab-specs" class="tab-panel">
                    <table class="specs-table">
                        <tbody>
                            <tr>
                                <td class="spec-name">Thương hiệu:</td>
                                <td><asp:Literal ID="litSpecBrand" runat="server"></asp:Literal></td>
                            </tr>
                            <tr>
                                <td class="spec-name">Dành cho:</td>
                                <td><asp:Literal ID="litSpecGender" runat="server"></asp:Literal></td>
                            </tr>
                            <tr>
                                <td class="spec-name">Đường kính mặt đồng hồ:</td>
                                <td><b><asp:Literal ID="litSpecDiameter" runat="server"></asp:Literal></b></td>
                            </tr>
                            <tr>
                                <td class="spec-name">Loại máy:</td>
                                <td>Máy Quartz / Automatic chính hãng</td>
                            </tr>
                            <tr>
                                <td class="spec-name">Chất liệu kính:</td>
                                <td>Kính Sapphire chống trầy xước / Kính khoáng chịu lực</td>
                            </tr>
                            <tr>
                                <td class="spec-name">Chất liệu vỏ & dây:</td>
                                <td>Thép không gỉ 316L cao cấp</td>
                            </tr>
                            <tr>
                                <td class="spec-name">Độ chịu nước:</td>
                                <td>100M / 10 ATM (Bơi lội, rửa tay, đi mưa an toàn)</td>
                            </tr>
                            <tr>
                                <td class="spec-name">Xuất xứ thương hiệu:</td>
                                <td>Nhật Bản / Thụy Sĩ</td>
                            </tr>
                            <tr>
                                <td class="spec-name">Chế độ bảo hành:</td>
                                <td>Quốc tế 1-2 năm + 5 năm tại KevLouis</td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <!-- Tab 3: Warranty Policy -->
                <div id="tab-warranty" class="tab-panel">
                    <h3 style="font-size:16px; font-weight:700; color:var(--primary-color); margin-bottom:12px;">
                        GÓI BẢO HÀNH ĐỘC QUYỀN "RED GUARANTEE" 5 NĂM TẠI KEVLOUIS
                    </h3>
                    <p style="margin-bottom:10px;">Khi mua sản phẩm tại KevLouis, khách hàng không chỉ nhận được chế độ bảo hành toàn cầu từ chính hãng mà còn được tặng thêm gói bảo hành mở rộng RED GUARANTEE 5 năm với các đặc quyền vượt trội:</p>
                    <ul style="padding-left:20px; line-height:1.8; margin-bottom:15px;">
                        <li>Miễn phí thay pin trọn đời cho toàn bộ đồng hồ máy Quartz.</li>
                        <li>Miễn phí công bảo dưỡng, tra dầu, cân chỉnh độ chính xác máy cơ định kỳ.</li>
                        <li>Hỗ trợ 50% chi phí linh kiện nếu đồng hồ gặp sự cố rơi vỡ ngoài phạm vi bảo hành.</li>
                        <li>Được kiểm tra độ chịu nước bằng thiết bị áp suất chân không Thụy Sĩ trước và sau khi sửa chữa.</li>
                    </ul>
                </div>
            </div>
        </asp:Panel>

        <kl:Reviews runat="server" ID="customerReviews" /><!-- 4. RELATED PRODUCTS -->
        <section class="section-wrap" style="margin-top:40px;">
            <div class="section-header">
                <div>
                    <span class="section-eyebrow">Curated Recommendations</span>
                    <h2 class="section-title">Tuyệt Tác Cùng Thương Hiệu &amp; Phân Khúc</h2>
                </div>
                <asp:HyperLink ID="lnkViewMoreRelated" runat="server" CssClass="section-view-all">Xem thêm &rarr;</asp:HyperLink>
            </div>

            <div class="product-grid">
                <asp:Repeater ID="rptRelatedProducts" runat="server">
                    <ItemTemplate>
                        <div class="product-card">
                            <div class="product-thumb-wrap">
                                <%# Convert.ToInt32(Eval("DiscountPercent")) > 0 ? "<span class='badge-discount'>-" + Eval("DiscountPercent") + "%</span>" : "" %>
                                <span class="badge-auth-tag">Chính Hãng</span>
                                <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>'>
                                    <img src='<%# ResolveUrl("~/Assets/images/products/" + (string.IsNullOrEmpty(Eval("Image") as string) ? "default-watch.jpg" : Eval("Image"))) %>' 
                                         alt='<%# Eval("Title") %>' class="product-thumb" />
                                </a>
                            </div>

                            <div class="product-info">
                                <span class="product-brand"><%# Eval("BrandName") %></span>
                                <h3 class="product-title">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' title='<%# Eval("Title") %>'>
                                        <%# Eval("Title") %>
                                    </a>
                                </h3>

                                <div class="product-spec-meta">
                                    <span class="spec-chip-diameter" title="Đường kính mặt đồng hồ">&#8960; Đường kính mặt: <b><%# Eval("DiameterText") %></b></span>
                                </div>

                                <div class="product-rating">
                                    ★★★★★ <span class="rating-count">(5.0)</span>
                                </div>

                                <div class="product-price-box">
                                    <span class="price-current"><%# string.Format("{0:N0} đ", Eval("Price")) %></span>
                                    <%# Convert.ToDecimal(Eval("OriginalPrice")) > Convert.ToDecimal(Eval("Price")) ? "<span class='price-original'>" + string.Format("{0:N0} đ", Eval("OriginalPrice")) + "</span>" : "" %>
                                </div>

                                <div class="product-actions">
                                    <a href='<%# "ProductDetail.aspx?id=" + Eval("ID_P") %>' class="btn-view-detail" style="grid-column: span 2;">Xem chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </section>

        <!-- Product Not Found Panel -->
        <asp:Panel ID="pnlNotFound" runat="server" Visible="false" CssClass="empty-results">
            <div class="empty-icon">⚠️</div>
            <h3>Không tìm thấy chiếc đồng hồ này</h3>
            <p>Sản phẩm bạn đang tìm kiếm không tồn tại hoặc đã ngừng kinh doanh trên hệ thống.</p>
            <a href="ProductList.aspx" class="btn-add-cart" style="display:inline-block; padding:10px 24px; font-size:13px;">
                Quay lại danh sách đồng hồ
            </a>
        </asp:Panel>
    </div>

    <!-- Modal xem ảnh phóng to -->
    <div id="photoLightboxModal" class="photo-modal-backdrop" onclick="if(event.target === this) closePhotoModal();">
        <div class="photo-modal-content">
            <button type="button" class="photo-modal-close" onclick="closePhotoModal()">&times;</button>
            <img id="lightboxImg" src="" alt="Ảnh chi tiết phóng to" />
        </div>
    </div>

    <!-- Modal Studio Thử Cổ Tay 3D (Virtual Wrist Try-On & Fit Advisor) -->
    <asp:Literal ID="litTryOnConfig" runat="server"></asp:Literal>
    <div id="wristTryOnModal" class="tryon-modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="tryonModalTitle"
         onclick="if(event.target === this) closeWristTryOnModal();">
        <div class="tryon-modal-dialog">
            <div class="tryon-modal-header">
                <div class="tryon-modal-title-wrap">
                    <span class="tryon-eyebrow">KevLouis 3D Wrist Studio &bull; Mô Hình Bàn Tay 3D Chân Thực Xoay 360&deg;</span>
                    <h3 id="tryonModalTitle">Thử Đồng Hồ Trên Cổ Tay 3D</h3>
                    <span id="tryonProductSubtitle" class="tryon-product-sub"></span>
                </div>
                <button type="button" class="tryon-close-btn" onclick="closeWristTryOnModal()" aria-label="Đóng">&times;</button>
            </div>

            <div class="tryon-modal-body">
                <!-- Cột trái: Sân khấu Cổ Tay 3D WebGL 360 độ -->
                <div class="tryon-stage-panel">
                    <div class="tryon-stage-toolbar">
                        <div class="tryon-angle-btns">
                            <button type="button" class="tryon-chip-btn" onclick="WristTryOn.snapAngle('top', this)">Chính diện</button>
                            <button type="button" class="tryon-chip-btn active" onclick="WristTryOn.snapAngle('hero', this)">Nghiêng 3D</button>
                            <button type="button" class="tryon-chip-btn" onclick="WristTryOn.snapAngle('side', this)">Cạnh núm</button>
                            <button type="button" class="tryon-chip-btn" onclick="WristTryOn.snapAngle('clasp', this)">Mặt dưới (Khóa)</button>
                            <button type="button" class="tryon-chip-btn active" id="btnTryonRuler" onclick="WristTryOn.toggleRuler()">Thước mm: Bật</button>
                        </div>
                        <div class="tryon-toolbar-subrow">
                            <span class="tryon-drag-hint">Kéo xoay 360&deg; &bull; Cuộn zoom</span>
                            <div class="tryon-gender-switch" role="group" aria-label="Chọn mô hình cổ tay 3D">
                                <button type="button" class="tryon-gender-btn active" data-hand-gender="male" onclick="WristTryOn.setHandGender('male', this)">Cổ tay Nam</button>
                                <button type="button" class="tryon-gender-btn" data-hand-gender="female" onclick="WristTryOn.setHandGender('female', this)">Cổ tay Nữ</button>
                            </div>
                        </div>
                    </div>

                    <div id="tryonStage3D" class="tryon-stage-3d tryon-webgl-stage">
                        <canvas id="tryonWebGLCanvas"></canvas>
                        <div id="tryonLoadingBadge" class="tryon-loading-badge">Đang dựng bàn tay 3D chân thực 360&deg;...</div>
                        <div id="tryonHudRuler" class="tryon-hud-ruler">
                            <span class="tryon-hud-pill">Cổ tay: <b id="tryonWristRulerVal">54.1 mm</b></span>
                            <span class="tryon-hud-pill">Mặt: <b id="tryonCaseDiaPill">40 mm</b> &bull; Càng L2L: <b id="tryonLugRulerVal">47.0 mm</b></span>
                        </div>
                    </div>

                    <!-- Thanh thông số tỷ lệ -->
                    <div class="tryon-stage-footer">
                        <div class="tryon-metrics-strip">
                            <span>Tỷ lệ thật: <b id="tryonScaleText">1:1 (mm thật 3D)</b></span>
                            <span>•</span>
                            <span>Độ phủ cổ tay: <b id="tryonCoverText">87%</b></span>
                        </div>
                        <span class="tryon-live-tag">&#9201; Đồng bộ thông số NSX &amp; giờ thực</span>
                    </div>
                </div>

                <!-- Cột phải: Thông số cố định theo SP, Đo cổ tay & Fit Advisor nổi bật -->
                <div class="tryon-controls-panel">
                    <!-- Thông số kích thước cố định của sản phẩm (Không dùng thanh kéo đường kính mặt) -->
                    <div class="tryon-spec-readonly">
                        <div class="tryon-spec-readonly-head">
                            <span class="tryon-spec-readonly-title">Thông số kích thước mẫu đồng hồ</span>
                            <span class="tryon-spec-fixed-pill">Cố định theo NSX</span>
                        </div>
                        <div class="tryon-spec-readonly-grid">
                            <div class="tryon-spec-cell">
                                <span>Đường kính mặt</span>
                                <strong id="specFixedDia">40 mm</strong>
                            </div>
                            <div class="tryon-spec-cell">
                                <span>Chiều dài càng (L2L)</span>
                                <strong id="specFixedL2L">47.0 mm</strong>
                            </div>
                            <div class="tryon-spec-cell">
                                <span>Độ dày thân vỏ</span>
                                <strong id="specFixedThick">12.0 mm</strong>
                            </div>
                        </div>
                        <div id="specFixedStrap" class="tryon-spec-strap-note">Dây nguyên bản: Chính hãng theo mẫu</div>
                    </div>

                    <!-- Chu vi cổ tay của khách hàng -->
                    <div class="tryon-control-group">
                        <div class="tryon-label-row">
                            <label for="tryonWristSlider">Chu vi cổ tay của bạn</label>
                            <span id="tryonWristReadout" class="tryon-readout">16.5 cm (~54.1 mm)</span>
                        </div>
                        <input id="tryonWristSlider" type="range" min="14.0" max="21.0" step="0.1" value="16.5" class="tryon-slider" />
                        <div class="tryon-range-hints">
                            <span id="tryonHintMin">14 cm (Tay nhỏ)</span>
                            <span id="tryonHintMid">16.5 cm (TB Châu Á)</span>
                            <span id="tryonHintMax">21 cm (Tay lớn)</span>
                        </div>
                    </div>

                    <div class="tryon-custom-row">
                        <div>
                            <span class="tryon-sub-label">Tông màu da thật:</span>
                            <div class="tryon-swatch-group">
                                <button type="button" class="tryon-skin-swatch" data-skin="light" title="Da sáng" style="background:#ecc4a8;" onclick="WristTryOn.setSkin('light', this)"></button>
                                <button type="button" class="tryon-skin-swatch active" data-skin="medium" title="Da tự nhiên" style="background:#c9926e;" onclick="WristTryOn.setSkin('medium', this)"></button>
                                <button type="button" class="tryon-skin-swatch" data-skin="tan" title="Da ngăm" style="background:#936041;" onclick="WristTryOn.setSkin('tan', this)"></button>
                            </div>
                        </div>
                        <div>
                            <span class="tryon-sub-label">Trang phục cổ tay:</span>
                            <div class="tryon-sleeve-group">
                                <button type="button" class="tryon-sleeve-btn active" data-sleeve="none" onclick="WristTryOn.setSleeve('none', this)">Tay trần</button>
                                <button type="button" class="tryon-sleeve-btn" data-sleeve="shirt" onclick="WristTryOn.setSleeve('shirt', this)">Sơ mi</button>
                                <button type="button" class="tryon-sleeve-btn" data-sleeve="suit" onclick="WristTryOn.setSleeve('suit', this)">Vest</button>
                            </div>
                        </div>
                    </div>

                    <div class="tryon-custom-row">
                        <div style="width:100%;">
                            <span class="tryon-sub-label">Thử phối kiểu dây đeo 3D:</span>
                            <div class="tryon-strap-group">
                                <button type="button" class="tryon-strap-btn active" data-strap="auto" onclick="WristTryOn.setStrap('auto', this)">Nguyên bản</button>
                                <button type="button" class="tryon-strap-btn" data-strap="steel" onclick="WristTryOn.setStrap('steel', this)">Thép</button>
                                <button type="button" class="tryon-strap-btn" data-strap="demi" onclick="WristTryOn.setStrap('demi', this)">Demi</button>
                                <button type="button" class="tryon-strap-btn" data-strap="gold" onclick="WristTryOn.setStrap('gold', this)">Vàng 18K</button>
                                <button type="button" class="tryon-strap-btn" data-strap="rosegold" onclick="WristTryOn.setStrap('rosegold', this)">Vàng Hồng</button>
                                <button type="button" class="tryon-strap-btn" data-strap="leather" onclick="WristTryOn.setStrap('leather', this)">Da</button>
                                <button type="button" class="tryon-strap-btn" data-strap="sport" onclick="WristTryOn.setStrap('sport', this)">Cao su</button>
                            </div>
                        </div>
                    </div>

                    <!-- HỘP ĐÁNH GIÁ ĐỘ VỪA VẶN (FIT ADVISOR NỔI BẬT CAO CẤP) -->
                    <div id="tryonFitBox" class="tryon-fit-box fit-theme-good">
                        <div class="tryon-fit-hero-top">
                            <div class="tryon-fit-title-col">
                                <span class="tryon-fit-eyebrow">&#9733; ĐÁNH GIÁ ĐỘ VỪA VẶN (FIT ADVISOR)</span>
                                <div class="tryon-fit-score-line">
                                    Điểm hợp tay: <strong id="tryonFitScoreVal">96/100</strong>
                                    <span class="tryon-fit-cover-chip" id="tryonFitCoverKpi">87% bề ngang tay</span>
                                </div>
                            </div>
                            <span id="tryonFitBadge" class="tryon-fit-badge is-good">&#10003; VỪA VẶN HOÀN HẢO</span>
                        </div>

                        <!-- Thước đo phân vùng trực quan (Nhỏ | Tỷ lệ vàng | Thể thao | Tràn càng) -->
                        <div class="tryon-fit-gauge-wrap">
                            <div class="tryon-fit-zones">
                                <div class="fit-zone fit-zone-small" title="Nhỏ gọn (<72%)"></div>
                                <div class="fit-zone fit-zone-golden" title="Tỷ lệ vàng (72% - 85%)"><span>TỶ LỆ VÀNG</span></div>
                                <div class="fit-zone fit-zone-sport" title="Thể thao (85% - 95%)"></div>
                                <div class="fit-zone fit-zone-over" title="Tràn càng (>95%)"></div>
                            </div>
                            <div id="tryonFitPin" class="tryon-fit-pin" style="left: 52%;">
                                <span id="tryonFitPinLabel" class="tryon-fit-pin-tag">87%</span>
                            </div>
                        </div>
                        <div class="tryon-fit-scale">
                            <span>Nhỏ (&lt;72%)</span>
                            <span class="fit-scale-golden">&#9733; Chuẩn Tỷ lệ vàng (72–85%)</span>
                            <span>Thể thao (85–95%)</span>
                            <span>Tràn (&gt;95%)</span>
                        </div>

                        <p id="tryonFitDesc" class="tryon-fit-desc"></p>

                        <div class="tryon-fit-suggest-callout">
                            <span id="tryonFitSuggest" class="tryon-fit-suggest"></span>
                            <a id="tryonFinderLink" href="Default.aspx#wristFinderSection" class="tryon-fit-finder-link">Tìm mẫu hợp cổ tay này &rarr;</a>
                        </div>
                    </div>

                    <!-- Hành động: Chụp ảnh PNG & Thêm vào giỏ hàng -->
                    <div class="tryon-actions-row">
                        <button type="button" class="tryon-btn-export" onclick="WristTryOn.exportPng()">
                            📸 Lưu ảnh thử tay (.PNG)
                        </button>
                        <button type="button" id="btnTryonAddCart" class="tryon-btn-cart" onclick="WristTryOn.addToCart()">
                            🛒 Thêm vào giỏ hàng
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/vendor/three.min.js") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/vendor/OrbitControls.js") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/watch-3d-catalog.js?v=20261210_v1") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/watch-3d-viewer.js?v=20261210_v1") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/hand-3d-mesh.js?v=20261210_v1") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/hand-3d-female-mesh.js?v=20261210_v2") %>"></script>
    <script type="text/javascript" src="<%= ResolveUrl("~/Assets/js/wrist-tryon-3d.js?v=20261210_v2") %>"></script>

    <script type="text/javascript">
        // Đổi sang chế độ Ảnh thực tế và hiển thị ảnh khi click thumbnail
        function switchDetailImage(thumbEl, newSrc) {
            if (window.Watch3DViewer) {
                Watch3DViewer.setMode('photo');
            }

            var mainImg = document.getElementById('imgMainProduct') || document.querySelector('.detail-main-img');
            if (!mainImg) return;
            
            mainImg.style.transition = 'opacity 0.2s ease';
            mainImg.style.opacity = '0.3';
            setTimeout(function() {
                mainImg.src = newSrc;
                mainImg.style.opacity = '1';
            }, 150);

            var allThumbs = document.querySelectorAll('#detailGalleryThumbs .thumb-item');
            for (var i = 0; i < allThumbs.length; i++) {
                allThumbs[i].classList.remove('active');
            }
            if (thumbEl) {
                thumbEl.classList.add('active');
            }
        }

        // Mở popup modal phóng to ảnh
        function openPhotoModal(imgSrc) {
            var modal = document.getElementById('photoLightboxModal');
            var img = document.getElementById('lightboxImg');
            if (modal && img) {
                img.src = imgSrc;
                modal.classList.add('show');
            }
        }

        function closePhotoModal() {
            var modal = document.getElementById('photoLightboxModal');
            if (modal) {
                modal.classList.remove('show');
            }
        }
    </script>
</asp:Content>

