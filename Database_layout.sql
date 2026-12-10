-- =========================================================================
-- DỰ ÁN BÀI TẬP LỚN: WEBSITE BÁN ĐỒNG HỒ (ASP.NET WEB FORMS - C# - LINQ TO SQL)
-- MÔN HỌC: LẬP TRÌNH WEB (ĐẠI HỌC ĐỒNG THÁP)
-- TÊN CSDL: layout (BẢN ĐẦY ĐỦ SCHEMA + DỮ LIỆU MẪU ĐỒNG BỘ TỪ MÁY PHÁT TRIỂN)
-- TƯƠNG THÍCH: MICROSOFT SQL SERVER 2012 / 2016 / 2019 / 2022
-- HƯỚNG DẪN: MỞ FILE NÀY TRÊN SSMS VÀ NHẤN F5 ĐỂ TẠO CSDL + NẠP TOÀN BỘ DỮ LIỆU
--
-- !!! CẢNH BÁO: SCRIPT NÀY XÓA VÀ TẠO LẠI TOÀN BỘ 6 BẢNG => MẤT DỮ LIỆU CŨ !!!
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

-- 3. TẠO 3 BẢNG LÕI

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

CREATE TABLE dbo.PageItems (
    ID_P        INT IDENTITY(1,1) NOT NULL,
    ID_MN       INT               NOT NULL,
    Title       NVARCHAR(255)     NOT NULL,
    Sumary      NVARCHAR(500)     NULL,
    Contents    NVARCHAR(MAX)     NULL,
    CreaDate    DATETIME          NOT NULL DEFAULT GETDATE(),
    ModiDate    DATETIME          NULL DEFAULT GETDATE(),
    OrderKey    INT               NOT NULL DEFAULT 0,
    UserAdd     VARCHAR(50)       NULL,
    UserTest    VARCHAR(50)       NULL,
    Hide        BIT               NOT NULL DEFAULT 0,
    Image       NVARCHAR(255)     NULL,
    Gender      INT               NOT NULL DEFAULT 0, -- 0: Unisex, 1: Nam, 2: Nữ
    ItemType    INT               NOT NULL DEFAULT 1, -- 1: Sản phẩm, 2: Tin tức
    CONSTRAINT PK_PageItems PRIMARY KEY CLUSTERED (ID_P ASC),
    CONSTRAINT FK_PageItems_Menus FOREIGN KEY (ID_MN) REFERENCES dbo.Menus(ID_MN) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT CK_PageItems_Gender   CHECK (Gender IN (0, 1, 2)),
    CONSTRAINT CK_PageItems_ItemType CHECK (ItemType IN (1, 2))
);
GO

-- 4. TẠO 3 BẢNG MỞ RỘNG

CREATE TABLE dbo.ProductPrices (
    ID_P            INT             NOT NULL,
    Price           DECIMAL(18,0)   NOT NULL DEFAULT 0,
    OriginalPrice   DECIMAL(18,0)   NULL DEFAULT 0,
    StockQuantity   INT             NOT NULL DEFAULT 10,
    DiscountPercent INT             NULL DEFAULT 0,
    CONSTRAINT PK_ProductPrices PRIMARY KEY CLUSTERED (ID_P ASC),
    CONSTRAINT FK_ProductPrices_PageItems FOREIGN KEY (ID_P) REFERENCES dbo.PageItems(ID_P) ON DELETE CASCADE,
    CONSTRAINT CK_ProductPrices_Price    CHECK (Price >= 0),
    CONSTRAINT CK_ProductPrices_Stock    CHECK (StockQuantity >= 0),
    CONSTRAINT CK_ProductPrices_Discount CHECK (DiscountPercent IS NULL OR DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT CK_ProductPrices_Original CHECK (OriginalPrice IS NULL OR OriginalPrice = 0 OR Price <= OriginalPrice)
);
GO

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
    Username        VARCHAR(50)       NULL,
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID ASC),
    CONSTRAINT FK_Orders_Acounts FOREIGN KEY (Username) REFERENCES dbo.Acounts(Username) ON DELETE SET NULL,
    CONSTRAINT CK_Orders_Total  CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Orders_Status CHECK (Status IN (N'Chờ xử lý', N'Đã xác nhận', N'Đang giao', N'Đã hoàn tất', N'Đã hủy'))
);
GO

CREATE TABLE dbo.OrderDetails (
    DetailID    INT IDENTITY(1,1) NOT NULL,
    OrderID     INT               NOT NULL,
    ID_P        INT               NOT NULL,
    Quantity    INT               NOT NULL DEFAULT 1,
    UnitPrice   DECIMAL(18,0)     NOT NULL DEFAULT 0,
    LineTotal   AS (Quantity * UnitPrice),
    CONSTRAINT PK_OrderDetails PRIMARY KEY CLUSTERED (DetailID ASC),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_PageItems FOREIGN KEY (ID_P) REFERENCES dbo.PageItems(ID_P),
    CONSTRAINT CK_OrderDetails_Quantity  CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT UQ_OrderDetails_Order_Product UNIQUE (OrderID, ID_P)
);
GO

-- 5. CHÈN TOÀN BỘ DỮ LIỆU MẪU ĐỒNG BỘ 100%

-- Bảng dbo.Acounts (16 dòng)
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('admin', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Quản trị viên Hệ thống', 1, 'admin@watchstore.vn', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('anhloi', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Quốc Lợi', 2, 'loi@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('baochau93', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Lý Bảo Châu', 2, 'baochau93@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('duykhanh90', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Bùi Duy Khánh', 2, 'duykhanh90@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('giabao_ngo', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Ngô Gia Bảo', 2, 'giabao.ngo@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('hoangnam88', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Phạm Hoàng Nam', 2, 'hoangnam88@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('khanhvy97', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Huỳnh Khánh Vy', 2, 'khanhvy97@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('member', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Văn Khách', 2, 'khachhang@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('minhquan92', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Trần Minh Quân', 2, 'minhquan92@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('ngocanh_le', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Lê Ngọc Anh', 2, 'ngocanh.le@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('phuonglinh94', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Hoàng Phương Linh', 2, 'phuonglinh94@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('quocbao_vo', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Võ Quốc Bảo', 2, 'quocbao.vo@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('tuananh_do', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Đỗ Tuấn Anh', 2, 'tuananh.do@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('thanhhuyen96', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Đặng Thanh Huyền', 2, 'thanhhuyen96@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('thuthao95', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Thu Thảo', 2, 'thuthao95@gmail.com', 0, 1);
INSERT INTO dbo.Acounts (Username, Password, Fullname, Permission, Email, Lock, Active) VALUES ('trucphuong', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Trúc Phương', 2, 'trucphuong@gmail.com', 0, 1);
GO

-- Bảng dbo.Menus (10 dòng)
SET IDENTITY_INSERT dbo.Menus ON;
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (1, 0, 1, N'Trang chủ', N'Default.aspx', 1, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (2, 0, 1, N'Thương hiệu', N'#', 2, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (3, 0, 1, N'Đồng hồ Nam', N'ProductList.aspx?gender=1', 3, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (4, 0, 1, N'Đồng hồ Nữ', N'ProductList.aspx?gender=2', 4, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (5, 0, 1, N'Tin tức & Đánh giá', N'NewsList.aspx', 5, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (6, 0, 1, N'Liên hệ', N'Contact.aspx', 6, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (7, 2, 2, N'Casio Nhật Bản', N'ProductList.aspx?idmn=7', 1, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (8, 2, 2, N'Seiko Huyền thoại', N'ProductList.aspx?idmn=8', 2, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (9, 2, 2, N'Citizen Eco-Drive', N'ProductList.aspx?idmn=9', 3, 'admin', NULL, 0);
INSERT INTO dbo.Menus (ID_MN, Parent, Pos, Lable, UrlLink, OrderKey, UserAdd, UserTest, Hide) VALUES (10, 2, 2, N'Rolex Thụy Sĩ', N'ProductList.aspx?idmn=10', 4, 'admin', NULL, 0);
SET IDENTITY_INSERT dbo.Menus OFF;
GO

-- Bảng dbo.PageItems (22 dòng)
SET IDENTITY_INSERT dbo.PageItems ON;
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (1, 7, N'Đồng hồ Nam Casio Edifice EFR-539D', N'Thiết kế Chronograph thể thao mạnh mẽ, kính khoáng chịu lực, chống nước 100m.', N'<p>Đồng hồ Casio Edifice EFR-539D với mặt số nhiều lớp ấn tượng mang đến vẻ đẹp cá tính, phong trần cho phái mạnh. Vỏ và dây hoàn thiện từ thép không gỉ 316L sáng bóng theo thời gian.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 1, 'admin', NULL, 0, N'sp_casio_edifice_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (2, 7, N'Đồng hồ Casio G-Shock GA-2100-1A1', N'Dòng CasiOak vỏ Carbon siêu bền, kiểu dáng bát giác góc cạnh thời thượng.', N'<p>Mẫu đồng hồ G-Shock GA-2100 có thiết kế vỏ mỏng nhẹ được gia cố bằng sợi Carbon bảo vệ bộ máy tối đa trước mọi va đập mạnh. Chống nước vượt trội ở độ sâu 200m.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 2, 'admin', NULL, 0, N'sp_casio_gshock_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (3, 7, N'Đồng hồ Nữ Casio Baby-G BGA-280', N'Phong cách trẻ trung ngọt ngào, đa chức năng bấm giờ và đèn LED.', N'<p>Sự kết hợp hoàn hảo giữa độ bền của G-Shock và nét duyên dáng, nữ tính dành riêng cho các bạn nữ năng động.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 3, 'admin', NULL, 0, N'sp_casio_babyg_hd.jpg', 2, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (4, 8, N'Đồng hồ Nam Seiko 5 Sports SRPD55K1', N'Máy cơ Automatic Caliber 4R36, trữ cót 41 giờ, lộ đáy quyến rũ.', N'<p>Dòng Seiko 5 Sports tái sinh với diện mạo thợ lặn kinh điển. Vành bezel xoay một chiều, dạ quang LumiBrite phát sáng rực rỡ trong bóng tối.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 4, 'admin', NULL, 0, N'sp_seiko_5sports_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (5, 8, N'Đồng hồ Nam Seiko Presage Cocktail Time', N'Mặt vân Guilloche tỏa sáng như ly cocktail thượng hạng, kính vòm cong.', N'<p>Kiệt tác đồng hồ cổ điển chuẩn doanh nhân. Trang bị bộ máy cơ Automatic có hỗ trợ lên cót tay và dừng kim giây khi chỉnh giờ.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 5, 'admin', NULL, 0, N'sp_seiko_presage_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (6, 9, N'Đồng hồ Citizen Eco-Drive BM7100-59E', N'Công nghệ năng lượng ánh sáng độc quyền Eco-Drive, kính Sapphire nguyên khối.', N'<p>Không cần thay pin trong suốt quá trình sử dụng nhờ khả năng hấp thụ bất kỳ nguồn ánh sáng nào để sạc pin. Mặt kính Sapphire chống trầy xước tuyệt đối.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 6, 'admin', NULL, 0, N'sp_citizen_bm7100_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (7, 9, N'Đồng hồ Nữ Citizen Eco-Drive EM0500', N'Họa tiết xà cừ tinh xảo, đính pha lê lấp lánh sang trọng.', N'<p>Món trang sức đẳng cấp trên cổ tay phái đẹp với nét thanh mảnh và độ chính xác vượt trội.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 7, 'admin', NULL, 0, N'sp_citizen_em0500_hd.jpg', 2, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (8, 10, N'Đồng hồ Rolex Submariner Date 126610LN', N'Biểu tượng đồng hồ lặn thế giới, gốm Cerachrom, thép Oystersteel siêu bền.', N'<p>Đỉnh cao của nghệ thuật chế tác đồng hồ Thụy Sĩ. Bộ máy Calibre 3235 đạt chuẩn Superlative Chronometer chuẩn xác đến kinh ngạc.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 8, 'admin', NULL, 0, N'sp_rolex_submariner_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (9, 10, N'Đồng hồ Rolex Datejust 36mm M126234', N'Vành khía vàng trắng, dây Jubilee 5 mắt truyền thống quý tộc.', N'<p>Mẫu đồng hồ cổ điển trường tồn với thời gian, khẳng định vị thế và đẳng cấp của chủ nhân sở hữu.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 9, 'admin', NULL, 0, N'sp_rolex_datejust_hd.jpg', 0, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (10, 5, N'Hướng dẫn cách phân biệt đồng hồ thật và giả chuẩn chuyên gia', N'Cẩm nang toàn diện 6 bước kiểm định đồng hồ Thụy Sĩ & Nhật Bản: từ chuyển động kim trôi 28.800 vph, mặt kính Sapphire, khắc laser vành rehaut tới đối chiếu thẻ bảo hành quốc tế.', N'<p>Thị trường đồng hồ cao cấp hiện nay xuất hiện ngày càng nhiều sản phẩm làm giả tinh vi (từ hàng nhái phổ thông đến các phiên bản Super Fake sử dụng máy sao chép). Để bảo vệ giá trị sưu tầm và tài chính của mình, người mua cần nắm vững quy trình kiểm định 6 bước chuẩn phòng kỹ thuật Thụy Sĩ dưới đây.</p>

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
</div>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 10, 'admin', NULL, 0, N'news_phanbiet.jpg', 0, 2);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (11, 7, N'Đồng hồ Nữ Casio LTP-V007L-7B1 Tank Dây Da', N'Dáng Tank chữ nhật cổ điển thanh lịch, mặt số La Mã trắng tinh khôi, dây da đen mềm mại.', N'<p>Mẫu đồng hồ nữ Casio LTP-V007L-7B1 mang cảm hứng thiết kế Tank kinh điển với vỏ thép sáng bóng và mặt số La Mã trang nhã. Phù hợp đi làm, dạo phố với mức giá dễ tiếp cận và độ bền chuẩn Nhật Bản.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 11, 'admin', NULL, 0, N'sp_casio_ltpv007_hd.jpg', 2, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (12, 7, N'Đồng hồ Nam Casio MTP-1374D-1AV 6 Kim', N'Thiết kế 6 kim thể thao với 3 mặt phụ hiển thị lịch thứ, ngày và 24 giờ, chống nước 50m.', N'<p>Casio MTP-1374D-1AV sở hữu mặt số đen nam tính kết hợp vỏ và dây thép không gỉ chắc chắn. Ba đồng hồ phụ cân đối giúp theo dõi lịch ngày, thứ và định dạng 24 giờ tiện lợi mỗi ngày.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 12, 'admin', NULL, 0, N'sp_casio_mtp1374_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (13, 9, N'Đồng hồ Nam Citizen Tsuyosa Automatic NJ0150-81Z', N'Mặt số vàng nghệ rực rỡ, dây thép tích hợp dáng President, kính Sapphire kèm lúp Cyclops.', N'<p>Citizen Tsuyosa NJ0150-81Z nổi bật với sắc vàng mặt trời trẻ trung và bộ máy cơ Automatic Caliber 8210 trữ cót 40 giờ. Thiết kế dây đeo liền khối thời thượng tạo điểm nhấn đẳng cấp trên cổ tay.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 13, 'admin', NULL, 0, N'sp_citizen_tsuyosa_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (14, 8, N'Đồng hồ Nữ Seiko Lukia Solar SSVR131', N'Mặt xà cừ hồng phớt quyến rũ, cọc số La Mã vàng hồng, công nghệ năng lượng ánh sáng Solar.', N'<p>Seiko Lukia SSVR131 được chế tác dành riêng cho phái đẹp với dáng vỏ Tonneau thanh thoát, kính Sapphire chống trầy và bộ máy Solar không cần thay pin định kỳ.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 14, 'admin', NULL, 0, N'sp_seiko_lukia_hd.jpg', 2, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (15, 8, N'Đồng hồ Nam Seiko Prospex Alpinist SPB121J1', N'Mặt xanh lục bảo chải tia, kim Cathedral mạ vàng, bộ máy 6R35 trữ cót 70 giờ, chống nước 200m.', N'<p>Huyền thoại dã ngoại Seiko Alpinist SPB121J1 sở hữu vòng la bàn nội khu xoay độc đáo, kính Sapphire phủ chống lóa kèm lúp lịch ngày và dây da bò nâu sang trọng.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 15, 'admin', NULL, 0, N'sp_seiko_alpinist_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (16, 8, N'Đồng hồ Nam Grand Seiko Heritage Snowflake SBGA211', N'Bộ máy Spring Drive kim trôi tuyệt đối, mặt số tuyết rơi trứ danh, vỏ High-Intensity Titanium siêu nhẹ.', N'<p>Kiệt tác đỉnh cao từ Nhật Bản: Grand Seiko SBGA211 Snowflake kết hợp độ hoàn thiện đánh bóng Zaratsu soi gương cùng kim giây thép nung xanh lướt êm mượt không tì vết.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 16, 'admin', NULL, 0, N'sp_grandseiko_snowflake_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (17, 10, N'Đồng hồ Nữ Rolex Lady-Datejust 28mm M279171', N'Demi vàng hồng Everose 18K và thép Oystersteel, mặt sôcôla đính 10 viên kim cương tự nhiên.', N'<p>Rolex Lady-Datejust 28mm M279171 tôn vinh nét quý phái với vành khía vàng hồng Everose, dây Jubilee 5 mắt uyển chuyển và bộ máy Calibre 2236 chuẩn Superlative Chronometer.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 17, 'admin', NULL, 0, N'sp_rolex_ladydatejust_hd.jpg', 2, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (18, 10, N'Đồng hồ Rolex GMT-Master II 126715CHNR Root Beer Vàng Hồng 18K', N'Chế tác từ vàng hồng Everose nguyên khối 18K, vành gốm Cerachrom hai màu đen-nâu biểu tượng.', N'<p>Phiên bản Root Beer vàng hồng nguyên khối 18K sở hữu bộ máy Calibre 3285 hỗ trợ hiển thị hai múi giờ độc lập, trữ cót 70 giờ cùng độ sang trọng bậc nhất của dòng GMT-Master II.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 18, 'admin', NULL, 0, N'sp_rolex_gmt_rootbeer_hd.jpg', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (19, 10, N'Đồng hồ Rolex Day-Date 40mm 228238 Vàng Khối 18K', N'Đồng hồ Tổng thống bằng vàng vàng 18K nguyên khối, mặt số xanh lục bảo cọc La Mã, dây President.', N'<p>Rolex Day-Date 40mm 228238 là biểu tượng quyền lực đỉnh cao với ô hiển thị trọn vẹn thứ trong tuần tại góc 12 giờ, dây President bán nguyệt 3 mắt và bộ máy Calibre 3255.</p>', '2026-12-05T14:39:49.077', '2026-12-05T14:39:49.077', 19, 'admin', NULL, 0, N'sp_rolex_daydate_gold_hd.jpg', 0, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (20, 10, N'Đồng hồ Rolex Cosmograph Daytona Rainbow 116595RBOW Vàng Hồng 18K', N'Siêu phẩm sưu tầm gần 3 tỷ VNĐ: vàng hồng 18K, vành đính 36 viên Sapphire cầu vồng, vấu nạm 56 viên kim cương. Đường kính mặt 40 mm.', N'<p>Tuyệt tác Haute Horlogerie hiếm bậc nhất hành tinh: Rolex Daytona Rainbow 116595RBOW trang bị vành bezel nạm 36 viên sapphire chuyển sắc cầu vồng cắt Baguette, cọc số sapphire cùng mặt số phụ tinh thể vàng hồng 18K lộng lẫy và bộ máy Chronograph Calibre 4130 huyền thoại.</p>', '2026-12-05T14:39:49.077', '2026-12-09T19:00:09.023', 20, 'admin', NULL, 0, N'sp_rolex_daytona_rainbow_hd.jpg', 0, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (21, 10, N'kevins', N'hi. Đường kính mặt 43 mm.', N'hi', '2026-12-09T18:58:03.773', '2026-12-09T18:58:03.773', 0, 'admin', NULL, 1, N'310ee091_tải xuống.webp', 1, 1);
INSERT INTO dbo.PageItems (ID_P, ID_MN, Title, Sumary, Contents, CreaDate, ModiDate, OrderKey, UserAdd, UserTest, Hide, Image, Gender, ItemType) VALUES (22, 9, N'anhloi', N'hi. Đường kính mặt 43 mm.', N'ha', '2026-12-09T19:01:47.480', '2026-12-09T19:01:47.480', 0, 'admin', NULL, 1, N'304afcc6_1796816850835_2130802976991626554_3893233267732609967_6d77b35008ee5c6f4adc07503d2fae05.jpg', 1, 1);
SET IDENTITY_INSERT dbo.PageItems OFF;
GO

-- Bảng dbo.ProductPrices (21 dòng)
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (1, 3450000, 3900000, 25, 12);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (2, 2890000, 3200000, 40, 10);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (3, 2200000, 2500000, 15, 12);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (4, 5600000, 6200000, 18, 10);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (5, 9800000, 11000000, 8, 11);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (6, 6200000, 6800000, 12, 9);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (7, 4750000, 5300000, 20, 10);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (8, 345000000, 360000000, 2, 4);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (9, 285000000, 299000000, 3, 5);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (11, 1150000, 1350000, 35, 15);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (12, 1890000, 2200000, 30, 14);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (13, 9450000, 10800000, 14, 13);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (14, 8200000, 9200000, 10, 11);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (15, 18500000, 20500000, 7, 10);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (16, 158000000, 168000000, 4, 6);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (17, 415000000, 435000000, 3, 5);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (18, 1180000000, 1250000000, 2, 6);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (19, 1450000000, 1520000000, 2, 5);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (20, 2980000000, 3150000000, 17, 5);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (21, 17000000, 20000000, 20, 8);
INSERT INTO dbo.ProductPrices (ID_P, Price, OriginalPrice, StockQuantity, DiscountPercent) VALUES (22, 21080000, 30000000, 19, 6);
GO

-- Bảng dbo.Orders (38 dòng)
SET IDENTITY_INSERT dbo.Orders ON;
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (1, N'Keivns', '0123456789', 'sang735437@gmail.com', N'dug', NULL, 21080000, '2026-12-09T19:03:49.623', N'Đã hoàn tất', NULL);
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (7, N'Trần Minh Quân', '0908124567', 'minhquan92@gmail.com', N'128 Lê Lợi, Phường Bến Thành, Quận 1, TP. Hồ Chí Minh', N'Giao giờ hành chính, kiểm tra trước khi thanh toán', 6750000, '2026-07-05T10:15:00.000', N'Đã hoàn tất', 'minhquan92');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (8, N'Lê Ngọc Anh', '0913456789', 'ngocanh.le@gmail.com', N'45 Võ Văn Tần, Phường Võ Thị Sáu, Quận 3, TP. Hồ Chí Minh', N'Gói quà sinh nhật giúp em', 6950000, '2026-07-12T14:40:00.000', N'Đã hoàn tất', 'ngocanh_le');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (9, N'Phạm Hoàng Nam', '0939876543', 'hoangnam88@gmail.com', N'72 Nguyễn Huệ, Phường 2, TP. Cao Lãnh, Đồng Tháp', N'Hỗ trợ cắt mắt dây vừa cổ tay 16.5cm', 18500000, '2026-07-20T16:20:00.000', N'Đã hoàn tất', 'hoangnam88');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (10, N'Võ Quốc Bảo', '0905678123', 'quocbao.vo@gmail.com', N'88 Bạch Đằng, Quận Hải Châu, Đà Nẵng', N'Khách VIP nhận tại showroom kèm thẻ bảo hành toàn cầu', 285000000, '2026-07-28T11:05:00.000', N'Đã hoàn tất', 'quocbao_vo');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (11, N'Nguyễn Thu Thảo', '0978234561', 'thuthao95@gmail.com', N'19 Trần Thái Tông, Quận Cầu Giấy, Hà Nội', N'Giao nhanh trong ngày', 9350000, '2026-08-03T09:30:00.000', N'Đã hoàn tất', 'thuthao95');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (12, N'Bùi Duy Khánh', '0987654321', 'duykhanh90@gmail.com', N'56 Đường 30/4, Quận Ninh Kiều, Cần Thơ', N'Kèm khăn lau microfiber', 12340000, '2026-08-11T15:10:00.000', N'Đã hoàn tất', 'duykhanh90');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (13, N'Đặng Thanh Huyền', '0918345901', 'thanhhuyen96@gmail.com', N'34 Hùng Vương, Phường 2, TP. Sa Đéc, Đồng Tháp', N'Gọi điện trước 30 phút', 9800000, '2026-08-18T18:25:00.000', N'Đã hoàn tất', 'thanhhuyen96');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (14, N'Đỗ Tuấn Anh', '0938112233', 'tuananh.do@gmail.com', N'105 Ấp Bắc, Phường 5, TP. Mỹ Tho, Tiền Giang', N'Khách VIP Grand Seiko, thanh toán chuyển khoản', 158000000, '2026-08-24T13:50:00.000', N'Đã hoàn tất', 'tuananh_do');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (15, N'Huỳnh Khánh Vy', '0944556677', 'khanhvy97@gmail.com', N'82 Nguyễn Đức Cảnh, Phú Mỹ Hưng, Quận 7, TP. Hồ Chí Minh', N'Khách đổi ý chọn mẫu khác', 3450000, '2026-08-29T20:10:00.000', N'Đã hủy', 'khanhvy97');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (16, N'Hoàng Phương Linh', '0909456123', 'phuonglinh94@gmail.com', N'22 Hàng Bài, Quận Hoàn Kiếm, Hà Nội', N'Đóng hộp sang trọng tặng đối tác', 12950000, '2026-09-04T10:45:00.000', N'Đã hoàn tất', 'phuonglinh94');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (17, N'Ngô Gia Bảo', '0966778899', 'giabao.ngo@gmail.com', N'15 Võ Văn Ngân, TP. Thủ Đức, TP. Hồ Chí Minh', N'Giao tận nơi miễn phí COD', 8090000, '2026-09-10T14:15:00.000', N'Đã hoàn tất', 'giabao_ngo');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (18, N'Trần Minh Quân', '0908124567', 'minhquan92@gmail.com', N'128 Lê Lợi, Phường Bến Thành, Quận 1, TP. Hồ Chí Minh', N'Khách quen nâng cấp lên Rolex Submariner', 345000000, '2026-09-17T11:30:00.000', N'Đã hoàn tất', 'minhquan92');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (19, N'Lý Bảo Châu', '0919223344', 'baochau93@gmail.com', N'210 Điện Biên Phủ, Quận Bình Thạnh, TP. Hồ Chí Minh', N'Mua tặng nhóm bạn thân', 5550000, '2026-09-22T16:05:00.000', N'Đã hoàn tất', 'baochau93');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (20, N'Phạm Hoàng Nam', '0939876543', 'hoangnam88@gmail.com', N'72 Nguyễn Huệ, Phường 2, TP. Cao Lãnh, Đồng Tháp', N'Kèm voucher giảm 200k cho lần sau', 19250000, '2026-09-28T19:20:00.000', N'Đã hoàn tất', 'hoangnam88');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (21, N'Lê Ngọc Anh', '0913456789', 'ngocanh.le@gmail.com', N'45 Võ Văn Tần, Phường Võ Thị Sáu, Quận 3, TP. Hồ Chí Minh', N'Quà kỷ niệm, giao trực tiếp bởi chuyên viên', 415000000, '2026-10-03T10:00:00.000', N'Đã hoàn tất', 'ngocanh_le');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (22, N'Võ Quốc Bảo', '0905678123', 'quocbao.vo@gmail.com', N'88 Bạch Đằng, Quận Hải Châu, Đà Nẵng', N'Giao giờ hành chính', 8490000, '2026-10-09T13:40:00.000', N'Đã hoàn tất', 'quocbao_vo');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (23, N'Bùi Duy Khánh', '0987654321', 'duykhanh90@gmail.com', N'56 Đường 30/4, Quận Ninh Kiều, Cần Thơ', N'Kiểm tra số serial trước khi nhận', 24700000, '2026-10-15T15:55:00.000', N'Đã hoàn tất', 'duykhanh90');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (24, N'Nguyễn Thu Thảo', '0978234561', 'thuthao95@gmail.com', N'19 Trần Thái Tông, Quận Cầu Giấy, Hà Nội', N'Quà 20/10 — gói hộp nơ vàng', 8200000, '2026-10-20T09:20:00.000', N'Đã hoàn tất', 'thuthao95');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (25, N'Đỗ Tuấn Anh', '0938112233', 'tuananh.do@gmail.com', N'105 Ấp Bắc, Phường 5, TP. Mỹ Tho, Tiền Giang', N'Đặt 2 chiếc cho anh em trong công ty', 18900000, '2026-10-25T17:10:00.000', N'Đã hoàn tất', 'tuananh_do');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (26, N'Đặng Thanh Huyền', '0918345901', 'thanhhuyen96@gmail.com', N'34 Hùng Vương, Phường 2, TP. Sa Đéc, Đồng Tháp', N'Trùng đơn đặt nhầm', 5340000, '2026-10-30T21:00:00.000', N'Đã hủy', 'thanhhuyen96');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (27, N'Huỳnh Khánh Vy', '0944556677', 'khanhvy97@gmail.com', N'82 Nguyễn Đức Cảnh, Phú Mỹ Hưng, Quận 7, TP. Hồ Chí Minh', N'Cổ tay nữ 14.5cm, cắt mắt sẵn giúp em', 5900000, '2026-11-04T11:15:00.000', N'Đã hoàn tất', 'khanhvy97');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (28, N'Ngô Gia Bảo', '0966778899', 'giabao.ngo@gmail.com', N'15 Võ Văn Ngân, TP. Thủ Đức, TP. Hồ Chí Minh', N'Grand Seiko Snowflake — giao bảo hiểm 100%', 158000000, '2026-11-09T14:30:00.000', N'Đã hoàn tất', 'giabao_ngo');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (29, N'Hoàng Phương Linh', '0909456123', 'phuonglinh94@gmail.com', N'22 Hàng Bài, Quận Hoàn Kiếm, Hà Nội', N'Rolex Datejust 36mm — nhận tại showroom', 285000000, '2026-11-14T10:50:00.000', N'Đã hoàn tất', 'phuonglinh94');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (30, N'Lý Bảo Châu', '0919223344', 'baochau93@gmail.com', N'210 Điện Biên Phủ, Quận Bình Thạnh, TP. Hồ Chí Minh', N'Gói quà tặng mẹ', 10400000, '2026-11-18T16:40:00.000', N'Đã hoàn tất', 'baochau93');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (31, N'Trần Minh Quân', '0908124567', 'minhquan92@gmail.com', N'128 Lê Lợi, Phường Bến Thành, Quận 1, TP. Hồ Chí Minh', N'Combo Seiko công sở & dã ngoại', 28300000, '2026-11-22T12:15:00.000', N'Đã hoàn tất', 'minhquan92');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (32, N'Phạm Hoàng Nam', '0939876543', 'hoangnam88@gmail.com', N'72 Nguyễn Huệ, Phường 2, TP. Cao Lãnh, Đồng Tháp', N'Săn sale Black Friday', 9230000, '2026-11-25T18:05:00.000', N'Đã hoàn tất', 'hoangnam88');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (33, N'Bùi Duy Khánh', '0987654321', 'duykhanh90@gmail.com', N'56 Đường 30/4, Quận Ninh Kiều, Cần Thơ', N'Đặt cọc & thanh toán đủ tại showroom', 345000000, '2026-11-28T15:25:00.000', N'Đã hoàn tất', 'duykhanh90');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (34, N'Võ Quốc Bảo', '0905678123', 'quocbao.vo@gmail.com', N'88 Bạch Đằng, Quận Hải Châu, Đà Nẵng', N'Giao trước cuối tháng', 15650000, '2026-11-30T19:45:00.000', N'Đã hoàn tất', 'quocbao_vo');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (35, N'Lê Ngọc Anh', '0913456789', 'ngocanh.le@gmail.com', N'45 Võ Văn Tần, Phường Võ Thị Sáu, Quận 3, TP. Hồ Chí Minh', N'Rolex Lady-Datejust 28mm — giao bảo mật VIP', 415000000, '2026-12-02T10:30:00.000', N'Đã hoàn tất', 'ngocanh_le');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (36, N'Đỗ Tuấn Anh', '0938112233', 'tuananh.do@gmail.com', N'105 Ấp Bắc, Phường 5, TP. Mỹ Tho, Tiền Giang', N'Đang vận chuyển nhanh tới TP. Mỹ Tho', 15400000, '2026-12-04T14:10:00.000', N'Đang giao', 'tuananh_do');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (37, N'Nguyễn Thu Thảo', '0978234561', 'thuthao95@gmail.com', N'19 Trần Thái Tông, Quận Cầu Giấy, Hà Nội', N'Đang giao nội thành Hà Nội', 12950000, '2026-12-06T11:20:00.000', N'Đang giao', 'thuthao95');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (38, N'Ngô Gia Bảo', '0966778899', 'giabao.ngo@gmail.com', N'15 Võ Văn Ngân, TP. Thủ Đức, TP. Hồ Chí Minh', N'Rolex GMT-Master II Root Beer — xe chuyên dụng giao VIP', 1180000000, '2026-12-07T16:00:00.000', N'Đang giao', 'giabao_ngo');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (39, N'Đặng Thanh Huyền', '0918345901', 'thanhhuyen96@gmail.com', N'34 Hùng Vương, Phường 2, TP. Sa Đéc, Đồng Tháp', N'Đã xác nhận đơn, chờ đóng gói bảo hiểm', 158000000, '2026-12-08T09:45:00.000', N'Đã xác nhận', 'thanhhuyen96');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (40, N'Huỳnh Khánh Vy', '0944556677', 'khanhvy97@gmail.com', N'82 Nguyễn Đức Cảnh, Phú Mỹ Hưng, Quận 7, TP. Hồ Chí Minh', N'Đã xác nhận size dây nữ 14cm', 10600000, '2026-12-09T13:20:00.000', N'Đã xác nhận', 'khanhvy97');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (41, N'Nguyễn Trúc Phương', '0909887766', 'trucphuong@gmail.com', N'68 Lý Thường Kiệt, Phường 1, TP. Cao Lãnh, Đồng Tháp', N'Chị Trúc Phương đặt cặp đồng hồ nữ thanh lịch — đã nhận đủ', 9350000, '2026-12-09T17:15:00.000', N'Đã hoàn tất', 'trucphuong');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (42, N'Lý Bảo Châu', '0919223344', 'baochau93@gmail.com', N'210 Điện Biên Phủ, Quận Bình Thạnh, TP. Hồ Chí Minh', N'Mới đặt sáng nay, gọi xác nhận giúp em', 21390000, '2026-12-10T08:50:00.000', N'Chờ xử lý', 'baochau93');
INSERT INTO dbo.Orders (OrderID, CustomerName, CustomerPhone, CustomerEmail, DeliveryAddress, OrderNotes, TotalAmount, OrderDate, Status, Username) VALUES (43, N'Nguyễn Trúc Phương', '0909887766', 'trucphuong@gmail.com', N'68 Lý Thường Kiệt, Phường 1, TP. Cao Lãnh, Đồng Tháp', N'Chị Trúc Phương đặt Rolex Lady-Datejust 28mm sau khi thử cổ tay nữ 3D', 415000000, '2026-12-10T10:40:00.000', N'Đang giao', 'trucphuong');
SET IDENTITY_INSERT dbo.Orders OFF;
GO

-- Bảng dbo.OrderDetails (59 dòng)
SET IDENTITY_INSERT dbo.OrderDetails ON;
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (1, 1, 22, 1, 21080000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (7, 7, 4, 1, 5600000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (8, 7, 11, 1, 1150000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (9, 8, 7, 1, 4750000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (10, 8, 3, 1, 2200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (11, 9, 15, 1, 18500000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (12, 10, 9, 1, 285000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (13, 11, 14, 1, 8200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (14, 11, 11, 1, 1150000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (15, 12, 13, 1, 9450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (16, 12, 2, 1, 2890000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (17, 13, 5, 1, 9800000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (18, 14, 16, 1, 158000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (19, 15, 1, 1, 3450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (20, 16, 14, 1, 8200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (21, 16, 7, 1, 4750000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (22, 17, 6, 1, 6200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (23, 17, 12, 1, 1890000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (24, 18, 8, 1, 345000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (25, 19, 3, 2, 2200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (26, 19, 11, 1, 1150000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (27, 20, 5, 1, 9800000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (28, 20, 13, 1, 9450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (29, 21, 17, 1, 415000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (30, 22, 4, 1, 5600000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (31, 22, 2, 1, 2890000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (32, 23, 15, 1, 18500000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (33, 23, 6, 1, 6200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (34, 24, 14, 1, 8200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (35, 25, 13, 2, 9450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (36, 26, 1, 1, 3450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (37, 26, 12, 1, 1890000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (38, 27, 7, 1, 4750000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (39, 27, 11, 1, 1150000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (40, 28, 16, 1, 158000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (41, 29, 9, 1, 285000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (42, 30, 14, 1, 8200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (43, 30, 3, 1, 2200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (44, 31, 15, 1, 18500000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (45, 31, 5, 1, 9800000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (46, 32, 2, 2, 2890000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (47, 32, 1, 1, 3450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (48, 33, 8, 1, 345000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (49, 34, 13, 1, 9450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (50, 34, 6, 1, 6200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (51, 35, 17, 1, 415000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (52, 36, 5, 1, 9800000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (53, 36, 4, 1, 5600000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (54, 37, 14, 1, 8200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (55, 37, 7, 1, 4750000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (56, 38, 18, 1, 1180000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (57, 39, 16, 1, 158000000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (58, 40, 13, 1, 9450000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (59, 40, 11, 1, 1150000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (60, 41, 14, 1, 8200000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (61, 41, 11, 1, 1150000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (62, 42, 15, 1, 18500000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (63, 42, 2, 1, 2890000);
INSERT INTO dbo.OrderDetails (DetailID, OrderID, ID_P, Quantity, UnitPrice) VALUES (64, 43, 17, 1, 415000000);
SET IDENTITY_INSERT dbo.OrderDetails OFF;
GO

PRINT N'==> ĐÃ KHỞI TẠO CSDL layout VÀ NẠP ĐẦY ĐỦ DỮ LIỆU MẪU THÀNH CÔNG!';
GO
