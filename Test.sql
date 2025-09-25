-- Database Store
use Store
-- Bảng AdminUser
CREATE TABLE [dbo].[AdminUser] (
    [ID]           INT IDENTITY (1, 1) NOT NULL,
    [UserName]     NVARCHAR (50) NOT NULL,
    [RoleUser]     NVARCHAR (50) NOT NULL,
    [PasswordUser] NCHAR (50)    NOT NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC)
);

--Bang Category
CREATE TABLE [dbo].[Category] (
    [IDCate]   INT IDENTITY (1, 1) NOT NULL,
    [NameCate] NVARCHAR (50) NULL,
    PRIMARY KEY CLUSTERED ([IDCate] ASC)
);
--Bang Customer
CREATE TABLE [dbo].[Customer] (
    [IDCus]    INT  IDENTITY (1, 1) NOT NULL,
    [NameCus]  NVARCHAR (50) NULL,
    [PhoneCus] NVARCHAR (15)  NULL,
    [EmailCus] NVARCHAR (50) NULL,
    [UserName] varchar(50),
    [Password] nvarchar(50),
    PRIMARY KEY CLUSTERED ([IDCus] ASC)
);

--Bang Products
CREATE TABLE [dbo].[Product] (
    [ProductID]     INT		   IDENTITY (1, 1) NOT NULL,
    [NamePro]       NVARCHAR (50)  NULL,
    [DecriptionPro] NVARCHAR (50)  NULL,
    [CateID]        INT      NULL,
    [Price]         DECIMAL (18, 2) NULL,
    [ImagePro]      NVARCHAR (50)   NULL,
    PRIMARY KEY CLUSTERED ([ProductID] ASC),
    CONSTRAINT [FK_Pro_Category] FOREIGN KEY ([CateID]) REFERENCES [dbo].[Category] ([IDCate])
);
--Bang OrderPro
CREATE TABLE [dbo].[OrderPro] (
    [ID]               INT            IDENTITY (1, 1) NOT NULL,
    [DateOrder]        DATE           NULL,
    [IDCus]            INT            NULL,
    [AddressDeliverry] NVARCHAR (50) NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC),
    FOREIGN KEY ([IDCus]) REFERENCES [dbo].[Customer] ([IDCus])
);

--Bang OrderDetail
CREATE TABLE [dbo].[OrderDetail] (
    [ID]        INT        IDENTITY (1, 1) NOT NULL,
    [IDProduct] INT        NULL,
    [IDOrder]   INT        NULL,
    [Quantity]  INT        NULL,
    [UnitPrice] FLOAT (53) NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC),
    FOREIGN KEY ([IDProduct]) REFERENCES [dbo].[Product] ([ProductID]),
    FOREIGN KEY ([IDOrder]) REFERENCES [dbo].[OrderPro] ([ID])
);
--Bang Coupon
CREATE TABLE [dbo].[Coupon] (
    [ID] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [Code] NVARCHAR(20) NOT NULL,
    [Description] NVARCHAR(200) NOT NULL,
    [DiscountType] NVARCHAR(20) NOT NULL, -- 'Phần Trăm' hoặc 'Giá Cố Định'
    [DiscountValue] DECIMAL(18,2) NOT NULL,
    [MinimumOrderValue] DECIMAL(18,2) NOT NULL,
    [Quantity] INT NOT NULL,
    [UsedQuantity] INT NOT NULL DEFAULT 0,
    [StartDate] DATE NOT NULL,
    [EndDate] DATE NOT NULL,
    [IsActive] BIT NOT NULL DEFAULT 1,
    [CreatedDate] DATETIME NOT NULL DEFAULT GETDATE()
);
-- Thêm các cột mới vào bảng OrderPro
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'OrderPro' AND COLUMN_NAME = 'Status')
BEGIN
    ALTER TABLE [dbo].[OrderPro] 
    ADD [Status] NVARCHAR(50) NOT NULL DEFAULT N'Chờ xác nhận';
END

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'OrderPro' AND COLUMN_NAME = 'TotalAmount')
BEGIN
    ALTER TABLE [dbo].[OrderPro] 
    ADD [TotalAmount] DECIMAL(18,2) NULL;
END

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'OrderPro' AND COLUMN_NAME = 'DiscountAmount')
BEGIN
    ALTER TABLE [dbo].[OrderPro] 
    ADD [DiscountAmount] DECIMAL(18,2) NULL DEFAULT 0;
END

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'OrderPro' AND COLUMN_NAME = 'CouponCode')
BEGIN
    ALTER TABLE [dbo].[OrderPro] 
    ADD [CouponCode] NVARCHAR(20) NULL;
END
-- Tạo bảng lưu lịch sử trạng thái đơn hàng
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'OrderStatusHistory')
BEGIN
    CREATE TABLE [dbo].[OrderStatusHistory] (
        [ID] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [OrderID] INT NOT NULL,
        [Status] NVARCHAR(50) NOT NULL,
        [Description] NVARCHAR(200) NULL,
        [UpdatedBy] NVARCHAR(50) NULL,
        [UpdatedDate] DATETIME NOT NULL DEFAULT GETDATE(),
        FOREIGN KEY ([OrderID]) REFERENCES [dbo].[OrderPro]([ID])
    );
END
