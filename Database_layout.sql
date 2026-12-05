-- =========================================================================
-- DỰ ÁN BÀI TẬP LỚN: WEBSITE BÁN ĐỒNG HỒ (ASP.NET WEB FORMS - C# - LINQ TO SQL)
-- MÔN HỌC: LẬP TRÌNH WEB (ĐẠI HỌC ĐỒNG THÁP)
-- TÊN CSDL: layout          (PHIÊN BẢN 2 - ĐÃ CHỈNH SỬA)
-- TƯƠNG THÍCH: MICROSOFT SQL SERVER 2012 / 2016 / 2019 / 2022
-- HƯỚNG DẪN: MỞ TRÊN SSMS VÀ NHẤN F5 ĐỂ CHẠY TOÀN BỘ SCRIPT
--
-- !!! CẢNH BÁO: SCRIPT NÀY XÓA VÀ TẠO LẠI TOÀN BỘ 6 BẢNG => MẤT DỮ LIỆU CŨ !!!
--
-- CÁC THAY ĐỔI SO VỚI PHIÊN BẢN 1 (tên 6 bảng và tên các cột cũ giữ nguyên):
--   (1) Sumary CHỈ còn chứa phần tóm tắt. Giá lấy duy nhất từ ProductPrices.Price
--   (2) Thêm cột PageItems.Gender (0: Unisex, 1: Nam, 2: Nữ) để lọc Nam/Nữ
--   (3) Thêm cột PageItems.ItemType (1: Sản phẩm, 2: Tin tức)
--   (4) FK PageItems -> Menus đổi từ CASCADE sang NO ACTION (xóa menu còn sản phẩm sẽ bị chặn)
--   (5) Hide chỉ có nghĩa "ẩn khỏi website"; hết hàng xác định bằng StockQuantity = 0
--   (6) Thêm các ràng buộc CHECK / UNIQUE để chặn dữ liệu sai
--   (+) Sửa DiscountPercent của sản phẩm 1 từ 11 thành 12 cho khớp giá
-- =========================================================================

USE master;
GO

-- 1. TẠO CSDL LAYOUT NẾU CHƯA CÓ
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'layout')
BEGIN
    CREATE DATABASE layout;
    PRINT N'==> Đã tạo mới CSDL layout thành công!';
END
ELSE
BEGIN
    PRINT N'==> CSDL layout đã tồn tại, tiếp tục sử dụng.';
END
GO

USE layout;
GO

-- 2. XÓA BẢNG CŨ THEO THỨ TỰ RÀNG BUỘC KHÓA NGOẠI (NẾU CÓ) ĐỂ TẠO LẠI SẠCH SẼ
IF OBJECT_ID(N'dbo.OrderDetails', N'U') IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID(N'dbo.Orders', N'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID(N'dbo.ProductPrices', N'U') IS NOT NULL DROP TABLE dbo.ProductPrices;
IF OBJECT_ID(N'dbo.PageItems', N'U') IS NOT NULL DROP TABLE dbo.PageItems;
IF OBJECT_ID(N'dbo.Menus', N'U') IS NOT NULL DROP TABLE dbo.Menus;
IF OBJECT_ID(N'dbo.Acounts', N'U') IS NOT NULL DROP TABLE dbo.Acounts;
GO

-- 3. TẠO 3 BẢNG LÕI (GIỮ ĐÚNG TÊN BẢNG VÀ TÊN CỘT THEO ĐỀ CƯƠNG)

-- Bảng 3.1: Acounts (Quản lý tài khoản)
CREATE TABLE dbo.Acounts (
    Username    VARCHAR(50)     NOT NULL,
    Password    VARCHAR(256)    NOT NULL,
    Fullname    NVARCHAR(100)   NULL,
    Permission  INT             NOT NULL DEFAULT 2, -- 1: Admin, 2: Member
    Email       VARCHAR(100)    NULL,
    Lock        BIT             NOT NULL DEFAULT 0, -- 0: Bình thường, 1: Bị khóa
    Active      BIT             NOT NULL DEFAULT 1, -- 1: Đã kích hoạt
    CONSTRAINT PK_Acounts PRIMARY KEY CLUSTERED (Username ASC),
    CONSTRAINT CK_Acounts_Permission CHECK (Permission IN (1, 2))
);
GO

-- Bảng 3.2: Menus (Quản lý menu và danh mục thương hiệu đồng hồ)
CREATE TABLE dbo.Menus (
    ID_MN       INT IDENTITY(1,1) NOT NULL,
    Parent      INT               NOT NULL DEFAULT 0, -- 0: Menu gốc
    Pos         INT               NOT NULL DEFAULT 1, -- 1: Header, 2: Danh mục sản phẩm, 3: Footer
    Lable       NVARCHAR(150)     NOT NULL,
    UrlLink     NVARCHAR(255)     NULL,
    OrderKey    INT               NOT NULL DEFAULT 0,
    UserAdd     VARCHAR(50)       NULL,
    UserTest    VARCHAR(50)       NULL,
    Hide        BIT               NOT NULL DEFAULT 0, -- 0: Hiển thị, 1: Ẩn
    CONSTRAINT PK_Menus PRIMARY KEY CLUSTERED (ID_MN ASC),
    CONSTRAINT FK_Menus_Acounts FOREIGN KEY (UserAdd) REFERENCES dbo.Acounts(Username) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT CK_Menus_Pos    CHECK (Pos IN (1, 2, 3)),
    CONSTRAINT CK_Menus_Parent CHECK (Parent >= 0)
);
GO

-- Bảng 3.3: PageItems (Quản lý sản phẩm đồng hồ & tin tức)
CREATE TABLE dbo.PageItems (
    ID_P        INT IDENTITY(1,1) NOT NULL,
    ID_MN       INT               NOT NULL,
    Title       NVARCHAR(255)     NOT NULL,
    Sumary      NVARCHAR(500)     NULL,              -- (1) CHỈ chứa tóm tắt, KHÔNG chứa giá
    Contents    NVARCHAR(MAX)     NULL,
    CreaDate    DATETIME          NOT NULL DEFAULT GETDATE(),
    ModiDate    DATETIME          NULL DEFAULT GETDATE(),
    OrderKey    INT               NOT NULL DEFAULT 0,
    UserAdd     VARCHAR(50)       NULL,
    UserTest    VARCHAR(50)       NULL,
    Hide        BIT               NOT NULL DEFAULT 0, -- (5) 0: Hiển thị, 1: Ẩn khỏi website (hết hàng xem StockQuantity)
    Image       NVARCHAR(255)     NULL,
    Gender      INT               NOT NULL DEFAULT 0, -- (2) 0: Unisex/Không áp dụng, 1: Nam, 2: Nữ
    ItemType    INT               NOT NULL DEFAULT 1, -- (3) 1: Sản phẩm, 2: Tin tức
    CONSTRAINT PK_PageItems PRIMARY KEY CLUSTERED (ID_P ASC),
    -- (4) NO ACTION: không cho xóa menu nếu còn sản phẩm/bài viết thuộc menu đó. Hãy dùng Menus.Hide = 1 để ẩn.
    CONSTRAINT FK_PageItems_Menus FOREIGN KEY (ID_MN) REFERENCES dbo.Menus(ID_MN) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT CK_PageItems_Gender   CHECK (Gender IN (0, 1, 2)),
    CONSTRAINT CK_PageItems_ItemType CHECK (ItemType IN (1, 2))
);
GO

-- 4. TẠO 3 BẢNG MỞ RỘNG (HỖ TRỢ ĐẦY ĐỦ CHỨC NĂNG BÁN HÀNG)

-- Bảng 4.1: ProductPrices (Giá và số lượng tồn kho - NGUỒN GIÁ DUY NHẤT)
CREATE TABLE dbo.ProductPrices (
    ID_P            INT             NOT NULL,
    Price           DECIMAL(18,0)   NOT NULL DEFAULT 0,  -- Giá bán hiện tại (VNĐ)
    OriginalPrice   DECIMAL(18,0)   NULL DEFAULT 0,      -- Giá niêm yết ban đầu
    StockQuantity   INT             NOT NULL DEFAULT 10, -- Số lượng tồn kho (0 = hết hàng)
    DiscountPercent INT             NULL DEFAULT 0,      -- % Khuyến mãi
    CONSTRAINT PK_ProductPrices PRIMARY KEY CLUSTERED (ID_P ASC),
    CONSTRAINT FK_ProductPrices_PageItems FOREIGN KEY (ID_P) REFERENCES dbo.PageItems(ID_P) ON DELETE CASCADE,
    CONSTRAINT CK_ProductPrices_Price    CHECK (Price >= 0),
    CONSTRAINT CK_ProductPrices_Stock    CHECK (StockQuantity >= 0),
    CONSTRAINT CK_ProductPrices_Discount CHECK (DiscountPercent IS NULL OR DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT CK_ProductPrices_Original CHECK (OriginalPrice IS NULL OR OriginalPrice = 0 OR Price <= OriginalPrice)
);
GO

-- Bảng 4.2: Orders (Đơn đặt hàng)
CREATE TABLE dbo.Orders (
    OrderID         INT IDENTITY(1,1) NOT NULL,
    CustomerName    NVARCHAR(100)     NOT NULL,
    CustomerPhone   VARCHAR(20)       NOT NULL,
    CustomerEmail   VARCHAR(100)      NULL,
    DeliveryAddress NVARCHAR(300)     NOT NULL,
    OrderNotes      NVARCHAR(500)     NULL,
    TotalAmount     DECIMAL(18,0)     NOT NULL DEFAULT 0,
    OrderDate       DATETIME          NOT NULL DEFAULT GETDATE(),
    Status          NVARCHAR(50)      NOT NULL DEFAULT N'Chờ xử lý',
    Username        VARCHAR(50)       NULL, -- Khách vãng lai = NULL, hoặc liên kết với tài khoản
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID ASC),
    CONSTRAINT FK_Orders_Acounts FOREIGN KEY (Username) REFERENCES dbo.Acounts(Username) ON DELETE SET NULL,
    CONSTRAINT CK_Orders_Total  CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Orders_Status CHECK (Status IN (N'Chờ xử lý', N'Đã xác nhận', N'Đang giao', N'Đã hoàn tất', N'Đã hủy'))
);
GO

-- Bảng 4.3: OrderDetails (Chi tiết các sản phẩm trong đơn hàng)
CREATE TABLE dbo.OrderDetails (
    DetailID    INT IDENTITY(1,1) NOT NULL,
    OrderID     INT               NOT NULL,
    ID_P        INT               NOT NULL,
    Quantity    INT               NOT NULL DEFAULT 1,
    UnitPrice   DECIMAL(18,0)     NOT NULL DEFAULT 0,
    LineTotal   AS (Quantity * UnitPrice), -- Cột tính toán tự động
    CONSTRAINT PK_OrderDetails PRIMARY KEY CLUSTERED (DetailID ASC),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_PageItems FOREIGN KEY (ID_P) REFERENCES dbo.PageItems(ID_P),
    CONSTRAINT CK_OrderDetails_Quantity  CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT UQ_OrderDetails_Order_Product UNIQUE (OrderID, ID_P) -- Một sản phẩm chỉ 1 dòng trong 1 đơn
);
GO

-- 5. CHÈN DỮ LIỆU MẪU

-- 5.1. Dữ liệu bảng Acounts (Mật khẩu '123456' băm mã SHA-256)
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active)
VALUES 
('admin', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Quản trị viên Hệ thống', 1, 'admin@watchstore.vn', 0, 1),
('anhloi', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Quốc Lợi', 2, 'loi@gmail.com', 0, 1),
('member', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Văn Khách', 2, 'khachhang@gmail.com', 0, 1);
GO

-- 5.2. Dữ liệu bảng Menus (Cây menu đa cấp)
-- Menu cấp 1 (Menu gốc: Parent = 0)
-- (2) Menu Nam/Nữ nay lọc theo cột PageItems.Gender (gender=1: Nam, gender=2: Nữ)
INSERT INTO dbo.Menus (Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, Hide) VALUES
(0, 1, N'Trang chủ', 'Default.aspx', 1, 'admin', 0),                    -- ID_MN = 1
(0, 1, N'Thương hiệu', '#', 2, 'admin', 0),                             -- ID_MN = 2 (Cha của các hãng)
(0, 1, N'Đồng hồ Nam', 'ProductList.aspx?gender=1', 3, 'admin', 0),     -- ID_MN = 3
(0, 1, N'Đồng hồ Nữ', 'ProductList.aspx?gender=2', 4, 'admin', 0),      -- ID_MN = 4
(0, 1, N'Tin tức & Đánh giá', 'NewsList.aspx', 5, 'admin', 0),          -- ID_MN = 5
(0, 1, N'Liên hệ', 'Contact.aspx', 6, 'admin', 0);                      -- ID_MN = 6

-- Menu cấp 2 (Thương hiệu con thuộc Menu 'Thương hiệu' có ID_MN = 2)
INSERT INTO dbo.Menus (Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, Hide) VALUES
(2, 2, N'Casio Nhật Bản', 'ProductList.aspx?idmn=7', 1, 'admin', 0),    -- ID_MN = 7
(2, 2, N'Seiko Huyền thoại', 'ProductList.aspx?idmn=8', 2, 'admin', 0), -- ID_MN = 8
(2, 2, N'Citizen Eco-Drive', 'ProductList.aspx?idmn=9', 3, 'admin', 0), -- ID_MN = 9
(2, 2, N'Rolex Thụy Sĩ', 'ProductList.aspx?idmn=10', 4, 'admin', 0);    -- ID_MN = 10
GO

-- 5.3. Dữ liệu bảng PageItems
-- (1) Sumary chỉ còn tóm tắt (giá nằm ở ProductPrices)
-- (2) Gender: 0 Unisex, 1 Nam, 2 Nữ      (3) ItemType: 1 Sản phẩm, 2 Tin tức
INSERT INTO dbo.PageItems (ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, Hide, Image, Gender, ItemType) VALUES
-- Casio (ID_MN = 7)
(7, N'Đồng hồ Nam Casio Edifice EFR-539D', N'Thiết kế Chronograph thể thao mạnh mẽ, đường kính mặt 49.5 mm, kính khoáng chịu lực, chống nước 100m.', 
 N'<p>Đồng hồ Casio Edifice EFR-539D với mặt số nhiều lớp ấn tượng mang đến vẻ đẹp cá tính, phong trần cho phái mạnh. Đường kính mặt đồng hồ <b>49.5 mm</b> bề thế, vỏ và dây hoàn thiện từ thép không gỉ 316L sáng bóng theo thời gian.</p>', 
 GETDATE(), GETDATE(), 1, 'admin', 0, 'sp_casio_edifice_hd.jpg', 1, 1),

(7, N'Đồng hồ Casio G-Shock GA-2100-1A1', N'Dòng CasiOak vỏ Carbon siêu bền, đường kính mặt 45.4 mm, kiểu dáng bát giác góc cạnh thời thượng.', 
 N'<p>Mẫu đồng hồ G-Shock GA-2100 có thiết kế vỏ mỏng nhẹ (đường kính mặt đồng hồ <b>45.4 mm</b>, độ dày 11.8 mm) được gia cố bằng sợi Carbon bảo vệ bộ máy tối đa trước mọi va đập mạnh. Chống nước vượt trội ở độ sâu 200m.</p>', 
 GETDATE(), GETDATE(), 2, 'admin', 0, 'sp_casio_gshock_hd.jpg', 1, 1),

(7, N'Đồng hồ Nữ Casio Baby-G BGA-280', N'Phong cách trẻ trung ngọt ngào, đường kính mặt 43.4 mm năng động, đa chức năng bấm giờ và đèn LED.', 
 N'<p>Sự kết hợp hoàn hảo giữa độ bền của G-Shock và nét duyên dáng, nữ tính dành riêng cho các bạn nữ năng động với đường kính mặt đồng hồ <b>43.4 mm</b> cá tính và khả năng chống va đập vượt trội.</p>', 
 GETDATE(), GETDATE(), 3, 'admin', 0, 'sp_casio_babyg_hd.jpg', 2, 1),

-- Seiko (ID_MN = 8)
(8, N'Đồng hồ Nam Seiko 5 Sports SRPD55K1', N'Máy cơ Automatic Caliber 4R36, đường kính mặt 42.5 mm, trữ cót 41 giờ, lộ đáy quyến rũ.', 
 N'<p>Dòng Seiko 5 Sports tái sinh với diện mạo thợ lặn kinh điển, đường kính mặt đồng hồ <b>42.5 mm</b> khỏe khoắn. Vành bezel xoay một chiều, dạ quang LumiBrite phát sáng rực rỡ trong bóng tối.</p>', 
 GETDATE(), GETDATE(), 4, 'admin', 0, 'sp_seiko_5sports_hd.jpg', 1, 1),

(8, N'Đồng hồ Nam Seiko Presage Cocktail Time', N'Mặt vân Guilloche tỏa sáng như ly cocktail thượng hạng, đường kính mặt 40.5 mm, kính vòm cong.', 
 N'<p>Kiệt tác đồng hồ cổ điển chuẩn doanh nhân với đường kính mặt đồng hồ <b>40.5 mm</b> thanh lịch dễ lên tay. Trang bị bộ máy cơ Automatic có hỗ trợ lên cót tay và dừng kim giây khi chỉnh giờ.</p>', 
 GETDATE(), GETDATE(), 5, 'admin', 0, 'sp_seiko_presage_hd.jpg', 1, 1),

-- Citizen (ID_MN = 9)
(9, N'Đồng hồ Citizen Eco-Drive BM7100-59E', N'Công nghệ năng lượng ánh sáng độc quyền Eco-Drive, đường kính mặt 40 mm, kính Sapphire nguyên khối.', 
 N'<p>Không cần thay pin trong suốt quá trình sử dụng nhờ khả năng hấp thụ bất kỳ nguồn ánh sáng nào để sạc pin. Đường kính mặt đồng hồ <b>40 mm</b> chuẩn mực đi cùng mặt kính Sapphire chống trầy xước tuyệt đối.</p>', 
 GETDATE(), GETDATE(), 6, 'admin', 0, 'sp_citizen_bm7100_hd.jpg', 1, 1),

(9, N'Đồng hồ Nữ Citizen Eco-Drive EM0500', N'Họa tiết xà cừ tinh xảo, đường kính mặt 32 mm thanh mảnh, đính pha lê lấp lánh sang trọng.', 
 N'<p>Món trang sức đẳng cấp trên cổ tay phái đẹp với đường kính mặt đồng hồ <b>32 mm</b> duyên dáng, nét thiết kế thanh mảnh và độ chính xác vượt trội từ bộ máy Eco-Drive.</p>', 
 GETDATE(), GETDATE(), 7, 'admin', 0, 'sp_citizen_em0500_hd.jpg', 2, 1),

-- Rolex (ID_MN = 10)
(10, N'Đồng hồ Rolex Submariner Date 126610LN', N'Biểu tượng đồng hồ lặn thế giới, đường kính mặt 41 mm, gốm Cerachrom, thép Oystersteel siêu bền.', 
 N'<p>Đỉnh cao của nghệ thuật chế tác đồng hồ Thụy Sĩ với vỏ Oyster đường kính mặt đồng hồ <b>41 mm</b> cân đối hoàn mỹ. Bộ máy Calibre 3235 đạt chuẩn Superlative Chronometer chuẩn xác đến kinh ngạc.</p>', 
 GETDATE(), GETDATE(), 8, 'admin', 0, 'sp_rolex_submariner_hd.jpg', 1, 1),

(10, N'Đồng hồ Rolex Datejust 36mm M126234', N'Đường kính mặt 36 mm kinh điển, vành khía vàng trắng, dây Jubilee 5 mắt truyền thống quý tộc.', 
 N'<p>Mẫu đồng hồ cổ điển trường tồn với thời gian sở hữu đường kính mặt đồng hồ <b>36 mm</b> chuẩn tỷ lệ vàng Unisex, khẳng định vị thế và đẳng cấp của chủ nhân sở hữu.</p>', 
 GETDATE(), GETDATE(), 9, 'admin', 0, 'sp_rolex_datejust_hd.jpg', 0, 1),

-- Tin tức kiến thức (ID_MN = 5): ItemType = 2, không có giá
(5, N'Hướng dẫn cách phân biệt đồng hồ thật và giả chuẩn chuyên gia', N'Cẩm nang toàn diện 6 bước kiểm định đồng hồ Thụy Sĩ & Nhật Bản: từ chuyển động kim trôi 28.800 vph, mặt kính Sapphire, khắc laser vành rehaut tới đối chiếu thẻ bảo hành quốc tế.', 
 N'<p>Thị trường đồng hồ cao cấp hiện nay xuất hiện ngày càng nhiều sản phẩm làm giả tinh vi (từ hàng nhái phổ thông đến các phiên bản Super Fake sử dụng máy sao chép). Để bảo vệ giá trị sưu tầm và tài chính của mình, người mua cần nắm vững quy trình kiểm định 6 bước chuẩn phòng kỹ thuật Thụy Sĩ dưới đây.</p>

<h2>1. Quan sát mặt số, phông chữ và độ sắc nét của cọc số</h2>
<p>Mặt số (Dial) là nơi thể hiện trình độ chế tác rõ ràng nhất của một thương hiệu đồng hồ lâu đời. Khi soi dưới kính lúp chuyên dụng (10x):</p>
<ul>
    <li><strong>Phông chữ &amp; Logo thương hiệu:</strong> Đồng hồ chính hãng như Rolex, Seiko Presage hay Citizen có nét chữ in sắc gọn, mực nổi đồng đều, không lem viền và cân đối tuyệt đối theo trục tâm.</li>
    <li><strong>Cọc số &amp; Dạ quang:</strong> Các cọc số nổi bằng thép hoặc vàng trắng được vát cạnh bắt sáng tinh tế, lớp dạ quang Super-LumiNova hoặc LumiBrite phủ phẳng mịn, phát sáng xanh/lục đều trong bóng tối.</li>
    <li><strong>Ô lịch ngày &amp; Kính lúp Cyclops:</strong> Trên các dòng như Rolex Submariner hoặc Datejust, thấu kính Cyclops phóng đại đúng tỷ lệ <b>2.5 lần</b>, chữ số ngày nằm chính giữa ô cửa sổ và không có bóng viền xanh tím rẻ tiền.</li>
</ul>

<h2>2. Kiểm tra chuyển động kim giây &amp; tần số dao động bộ máy</h2>
<p>Tùy theo loại máy Quartz hay Automatic mà nhịp di chuyển của kim giây sẽ bộc lộ ngay chất lượng bộ máy bên trong:</p>
<ul>
    <li><strong>Đồng hồ cơ Automatic (Thụy Sĩ &amp; Nhật Bản):</strong> Bộ máy chuẩn Thụy Sĩ (như Calibre 3235) dao động ở tần số <b>28.800 nhịp/giờ (8 nhịp/giây)</b> giúp kim giây trôi êm mượt gần như liên tục. Máy giả giá rẻ thường chỉ đạt 21.600 vph hoặc bị giật khựng nhẹ khi đưa sát tai nghe.</li>
    <li><strong>Đồng hồ Quartz (Pin / Eco-Drive):</strong> Mỗi giây kim nhảy dứt khoát đúng một vạch chia phút, không rung lắc hay lệch vạch quá 0.2mm.</li>
</ul>

<h2>3. Thử nghiệm mặt kính Sapphire &amp; vành Bezel gốm</h2>
<p>Kính Sapphire nguyên khối có độ cứng đạt <b>9/10 trên thang Mohs</b> (chỉ sau kim cương). Bạn có thể áp dụng hai mẹo kiểm tra an toàn tại nhà:</p>
<ul>
    <li><strong>Mẹo giọt nước:</strong> Nhỏ một giọt nước sạch lên bề mặt kính sạch; trên kính Sapphire thật, giọt nước tụ tròn gọn và giữ nguyên khối khi nghiêng nhẹ thay vì loang rộng như kính thường.</li>
    <li><strong>Kiểm tra lớp phủ chống lóa (AR) &amp; Bezel:</strong> Vành gốm Cerachrom chính hãng có độ bóng sâu như men sứ, các chữ số khắc chìm phủ bạch kim hoặc vàng PVD đều tăm tắp, vòng xoay một chiều (Unidirectional Bezel) 120 khấc cho tiếng "tách" giòn chắc, không bị rơ lắc.</li>
</ul>

<h2>4. Trọng lượng thép 316L / Oystersteel &amp; Khắc Laser chi tiết ẩn</h2>
<p>Khi cầm thực tế trên tay, đồng hồ chính hãng luôn cho cảm giác đầm chắc nhưng các cạnh vấu (lugs) và mắt dây lại được bo vát mịn màng, không gây cấn tay.</p>
<ul>
    <li><strong>Kiểm tra vành trong (Rehaut) &amp; Số Serial:</strong> Các mẫu đồng hồ Thụy Sĩ đời mới được khắc laser dòng chữ thương hiệu và mã Serial sắc nét bên trong vành sát mặt kính, thẳng hàng tuyệt đối với các cọc chỉ phút.</li>
    <li><strong>Khóa gập &amp; Núm vặn (Crown):</strong> Khóa gập bấm chắc tay, khớp đóng khít không kêu lọc xọc; núm vặn ren (Screw-down) xoay mượt nhẹ, không bị kẹt ren.</li>
</ul>

<h2>5. Bảng đối chiếu nhanh: Chính Hãng vs Hàng Giả</h2>
<table class="article-compare-table">
    <thead>
        <tr>
            <th>Tiêu chí kiểm định</th>
            <th>Đồng hồ Chính Hãng (Authentic)</th>
            <th>Hàng Giả / Nhái (Fake)</th>
        </tr>
    </thead>
    <tbody>
        <tr>
            <td><b>Độ sắc nét mặt số &amp; kim</b></td>
            <td>Chữ khắc mảnh, sắc gọn dưới kính lúp 10x; bề mặt kim phẳng bóng không tì vết.</td>
            <td>Chữ hơi nhòe hoặc dày bất thường; viền kim có vết cắt dập thô.</td>
        </tr>
        <tr>
            <td><b>Chuyển động &amp; Âm thanh</b></td>
            <td>Máy cơ trôi mượt (28.800 vph), tiếng tích tắc đều êm khi đo trên máy Witschi.</td>
            <td>Kim chạy khựng nhẹ, tiếng máy kêu to và sai số lớn (+/- 30–60 giây/ngày).</td>
        </tr>
        <tr>
            <td><b>Dây đeo &amp; Khóa gập</b></td>
            <td>Thép 316L / Oystersteel nguyên khối, các mắt dây khít, khóa đóng mở chắc tay.</td>
            <td>Nhẹ hoặc nặng bất thường, khe hở mắt dây lỏng lẻo, cạnh thép sắc gây rát tay.</td>
        </tr>
        <tr>
            <td><b>Hồ sơ &amp; Bảo hành</b></td>
            <td>Đầy đủ hộp, sổ hướng dẫn, thẻ bảo hành quốc tế trùng Serial với thân vỏ.</td>
            <td>Thiếu thẻ, thẻ in mờ hoặc mã Serial in hàng loạt giống nhau trên nhiều chiếc.</td>
        </tr>
    </tbody>
</table>

<h2>6. Kiểm tra hộp sổ, thẻ bảo hành &amp; lựa chọn đại lý ủy quyền</h2>
<p>Dấu hiệu an toàn nhất vẫn là nguồn gốc phân phối. Một chiếc đồng hồ chính hãng luôn đi kèm thẻ bảo hành toàn cầu trùng khớp 100% số Serial khắc trên vỏ và hóa đơn bán hàng minh bạch.</p>

<div class="article-callout">
    <strong>Đặc quyền Kiểm định &amp; Bảo chứng tại KevLouis Watch:</strong><br />
    100% đồng hồ phân phối tại <b>KevLouis</b> đều là hàng chính hãng ủy quyền, đền tiền gấp 10 lần nếu phát hiện hàng giả, kèm chế độ bảo hành độc quyền <b>Red Guarantee 05 Năm</b> và kiểm tra chống nước bằng buồng nén chân không chuẩn Thụy Sĩ miễn phí.
</div>', 
 GETDATE(), GETDATE(), 10, 'admin', 0, 'news_phanbiet.jpg', 0, 2),

-- 10 sản phẩm đồng hồ bổ sung (ID_P từ 11 đến 20: từ bình dân đến siêu xa xỉ ~3 tỷ)
(7, N'Đồng hồ Nữ Casio LTP-V007L-7B1 Tank Dây Da', N'Dáng Tank chữ nhật cổ điển thanh lịch, đường kính mặt 22 mm nhỏ gọn, mặt số La Mã trắng tinh khôi, dây da đen mềm mại.',
 N'<p>Mẫu đồng hồ nữ Casio LTP-V007L-7B1 mang cảm hứng thiết kế Tank kinh điển (kích thước 31 × 22 mm, đường kính mặt đồng hồ <b>22 mm</b>) với vỏ thép sáng bóng và mặt số La Mã trang nhã. Phù hợp đi làm, dạo phố với mức giá dễ tiếp cận và độ bền chuẩn Nhật Bản.</p>',
 GETDATE(), GETDATE(), 11, 'admin', 0, 'sp_casio_ltpv007_hd.jpg', 2, 1),

(7, N'Đồng hồ Nam Casio MTP-1374D-1AV 6 Kim', N'Thiết kế 6 kim thể thao, đường kính mặt 43.5 mm, 3 mặt phụ hiển thị lịch thứ, ngày và 24 giờ, chống nước 50m.',
 N'<p>Casio MTP-1374D-1AV sở hữu đường kính mặt đồng hồ <b>43.5 mm</b> cùng mặt số đen nam tính kết hợp vỏ và dây thép không gỉ chắc chắn. Ba đồng hồ phụ cân đối giúp theo dõi lịch ngày, thứ và định dạng 24 giờ tiện lợi mỗi ngày.</p>',
 GETDATE(), GETDATE(), 12, 'admin', 0, 'sp_casio_mtp1374_hd.jpg', 1, 1),

(9, N'Đồng hồ Nam Citizen Tsuyosa Automatic NJ0150-81Z', N'Mặt số vàng nghệ rực rỡ, đường kính mặt 40 mm, dây thép tích hợp dáng President, kính Sapphire kèm lúp Cyclops.',
 N'<p>Citizen Tsuyosa NJ0150-81Z nổi bật với sắc vàng mặt trời trẻ trung, đường kính mặt đồng hồ <b>40 mm</b> vừa vặn cổ tay châu Á và bộ máy cơ Automatic Caliber 8210 trữ cót 40 giờ. Thiết kế dây đeo liền khối thời thượng tạo điểm nhấn đẳng cấp trên cổ tay.</p>',
 GETDATE(), GETDATE(), 13, 'admin', 0, 'sp_citizen_tsuyosa_hd.jpg', 1, 1),

(8, N'Đồng hồ Nữ Seiko Lukia Solar SSVR131', N'Mặt xà cừ hồng phớt quyến rũ, đường kính mặt 28 mm, cọc số La Mã vàng hồng, công nghệ năng lượng ánh sáng Solar.',
 N'<p>Seiko Lukia SSVR131 được chế tác dành riêng cho phái đẹp với dáng vỏ Tonneau thanh thoát (đường kính mặt đồng hồ <b>28 mm</b>), kính Sapphire chống trầy và bộ máy Solar không cần thay pin định kỳ.</p>',
 GETDATE(), GETDATE(), 14, 'admin', 0, 'sp_seiko_lukia_hd.jpg', 2, 1),

(8, N'Đồng hồ Nam Seiko Prospex Alpinist SPB121J1', N'Mặt xanh lục bảo chải tia, đường kính mặt 39.5 mm, kim Cathedral mạ vàng, bộ máy 6R35 trữ cót 70 giờ, chống nước 200m.',
 N'<p>Huyền thoại dã ngoại Seiko Alpinist SPB121J1 sở hữu đường kính mặt đồng hồ <b>39.5 mm</b> gọn gàng cổ điển, vòng la bàn nội khu xoay độc đáo, kính Sapphire phủ chống lóa kèm lúp lịch ngày và dây da bò nâu sang trọng.</p>',
 GETDATE(), GETDATE(), 15, 'admin', 0, 'sp_seiko_alpinist_hd.jpg', 1, 1),

(8, N'Đồng hồ Nam Grand Seiko Heritage Snowflake SBGA211', N'Bộ máy Spring Drive kim trôi tuyệt đối, đường kính mặt 41 mm, mặt số tuyết rơi trứ danh, vỏ High-Intensity Titanium siêu nhẹ.',
 N'<p>Kiệt tác đỉnh cao từ Nhật Bản: Grand Seiko SBGA211 Snowflake sở hữu đường kính mặt đồng hồ <b>41 mm</b> bằng Titanium siêu nhẹ, kết hợp độ hoàn thiện đánh bóng Zaratsu soi gương cùng kim giây thép nung xanh lướt êm mượt không tì vết.</p>',
 GETDATE(), GETDATE(), 16, 'admin', 0, 'sp_grandseiko_snowflake_hd.jpg', 1, 1),

(10, N'Đồng hồ Nữ Rolex Lady-Datejust 28mm M279171', N'Đường kính mặt 28 mm quý phái, Demi vàng hồng Everose 18K và thép Oystersteel, mặt sôcôla đính 10 viên kim cương tự nhiên.',
 N'<p>Rolex Lady-Datejust 28mm M279171 tôn vinh nét quý phái với đường kính mặt đồng hồ <b>28 mm</b> nhỏ nhắn tinh tế, vành khía vàng hồng Everose, dây Jubilee 5 mắt uyển chuyển và bộ máy Calibre 2236 chuẩn Superlative Chronometer.</p>',
 GETDATE(), GETDATE(), 17, 'admin', 0, 'sp_rolex_ladydatejust_hd.jpg', 2, 1),

(10, N'Đồng hồ Rolex GMT-Master II 126715CHNR Root Beer Vàng Hồng 18K', N'Chế tác từ vàng hồng Everose nguyên khối 18K, đường kính mặt 40 mm, vành gốm Cerachrom hai màu đen-nâu biểu tượng.',
 N'<p>Phiên bản Root Beer vàng hồng nguyên khối 18K sở hữu đường kính mặt đồng hồ <b>40 mm</b> chuẩn mực, trang bị bộ máy Calibre 3285 hỗ trợ hiển thị hai múi giờ độc lập, trữ cót 70 giờ cùng độ sang trọng bậc nhất của dòng GMT-Master II.</p>',
 GETDATE(), GETDATE(), 18, 'admin', 0, 'sp_rolex_gmt_rootbeer_hd.jpg', 1, 1),

(10, N'Đồng hồ Rolex Day-Date 40mm 228238 Vàng Khối 18K', N'Đồng hồ Tổng thống bằng vàng vàng 18K nguyên khối, đường kính mặt 40 mm, mặt số xanh lục bảo cọc La Mã, dây President.',
 N'<p>Rolex Day-Date 40mm 228238 là biểu tượng quyền lực đỉnh cao với đường kính mặt đồng hồ <b>40 mm</b> uy nghi, ô hiển thị trọn vẹn thứ trong tuần tại góc 12 giờ, dây President bán nguyệt 3 mắt và bộ máy Calibre 3255.</p>',
 GETDATE(), GETDATE(), 19, 'admin', 0, 'sp_rolex_daydate_gold_hd.jpg', 0, 1),

(10, N'Đồng hồ Rolex Cosmograph Daytona Rainbow 116595RBOW Vàng Hồng 18K', N'Siêu phẩm sưu tầm gần 3 tỷ VNĐ: vàng hồng 18K, đường kính mặt 40 mm, vành đính 36 viên Sapphire cầu vồng, vấu nạm 56 viên kim cương.',
 N'<p>Tuyệt tác Haute Horlogerie hiếm bậc nhất hành tinh: Rolex Daytona Rainbow 116595RBOW sở hữu đường kính mặt đồng hồ <b>40 mm</b> cân đối, trang bị vành bezel nạm 36 viên sapphire chuyển sắc cầu vồng cắt Baguette, cọc số sapphire cùng mặt số phụ tinh thể vàng hồng 18K lộng lẫy và bộ máy Chronograph Calibre 4130 huyền thoại.</p>',
 GETDATE(), GETDATE(), 20, 'admin', 0, 'sp_rolex_daytona_rainbow_hd.jpg', 0, 1);
GO

-- 5.4. Dữ liệu bảng ProductPrices (Ánh xạ 1-1 với các sản phẩm ID_P từ 1 đến 9 và 11 đến 20)
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES
(1, 3450000, 3900000, 25, 12),
(2, 2890000, 3200000, 40, 10),
(3, 2200000, 2500000, 15, 12),
(4, 5600000, 6200000, 18, 10),
(5, 9800000, 11000000, 8, 11),
(6, 6200000, 6800000, 12, 9),
(7, 4750000, 5300000, 20, 10),
(8, 345000000, 360000000, 2, 4),
(9, 285000000, 299000000, 3, 5),
(11, 1150000, 1350000, 35, 15),
(12, 1890000, 2200000, 30, 14),
(13, 9450000, 10800000, 14, 13),
(14, 8200000, 9200000, 10, 11),
(15, 18500000, 20500000, 7, 10),
(16, 158000000, 168000000, 4, 6),
(17, 415000000, 435000000, 3, 5),
(18, 1180000000, 1250000000, 2, 6),
(19, 1450000000, 1520000000, 2, 5),
(20, 2980000000, 3150000000, 1, 5);
GO

PRINT N'==> ĐÃ KHỞI TẠO CSDL (PHIÊN BẢN 2) VÀ CHÈN DỮ LIỆU MẪU THÀNH CÔNG!';
GO

-- =========================================================================
-- 6. CÁC CÂU TRUY VẤN KIỂM TRA (BÔI ĐEN TỪNG CÂU RỒI NHẤN F5 NẾU MUỐN CHẠY THỬ)
-- =========================================================================
/*
-- a) Danh sách sản phẩm kèm giá (chỉ lấy sản phẩm, đang hiển thị)
SELECT p.ID_P, p.Title, p.Gender, pr.Price, pr.OriginalPrice, pr.DiscountPercent, pr.StockQuantity
FROM dbo.PageItems p
INNER JOIN dbo.ProductPrices pr ON pr.ID_P = p.ID_P
WHERE p.ItemType = 1 AND p.Hide = 0
ORDER BY p.OrderKey;

-- b) Lọc đồng hồ Nam (menu "Đồng hồ Nam": gender = 1)
SELECT ID_P, Title FROM dbo.PageItems WHERE ItemType = 1 AND Gender = 1 AND Hide = 0;

-- c) Danh sách tin tức
SELECT ID_P, Title, Sumary FROM dbo.PageItems WHERE ItemType = 2 AND Hide = 0;

-- d) Sản phẩm hết hàng (không cần dùng Hide)
SELECT p.Title FROM dbo.PageItems p
INNER JOIN dbo.ProductPrices pr ON pr.ID_P = p.ID_P
WHERE pr.StockQuantity = 0;

-- e) Thử xóa menu còn sản phẩm: PHẢI BÁO LỖI (do NO ACTION)
-- DELETE FROM dbo.Menus WHERE ID_MN = 7;
*/
