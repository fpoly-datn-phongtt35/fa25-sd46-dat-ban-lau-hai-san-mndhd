-- ==================================================
--          SEAFOOD HOTPOT BOOKING SYSTEM DATABASE
-- ==================================================
-- Database: SeafoodHotpot
-- Description: Hệ thống đặt bàn lẩu hải sản
-- Created: 2025
-- ==================================================

USE [master]
GO

-- Tạo database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'SeafoodHotpot')
BEGIN
    CREATE DATABASE [SeafoodHotpot]
    CONTAINMENT = NONE
    ON PRIMARY 
    ( NAME = N'SeafoodHotpot', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL15.HAWOR\MSSQL\DATA\SeafoodHotpot.mdf' , SIZE = 73728KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
    LOG ON 
    ( NAME = N'SeafoodHotpot_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL15.HAWOR\MSSQL\DATA\SeafoodHotpot_log.ldf' , SIZE = 8192KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
    WITH CATALOG_COLLATION = DATABASE_DEFAULT
END
GO

USE [SeafoodHotpot]
GO

-- ==================================================
--          ROLES TABLE
-- ==================================================
CREATE TABLE [dbo].[Roles](
    [RoleId] [int] IDENTITY(1,1) NOT NULL,
    [RoleName] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](255) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED ([RoleId] ASC),
    CONSTRAINT [UQ_Roles_RoleName] UNIQUE ([RoleName])
)
GO

-- ==================================================
--          USERS TABLE
-- ==================================================
CREATE TABLE [dbo].[Users](
    [UserId] [int] IDENTITY(1,1) NOT NULL,
    [Username] [nvarchar](100) NOT NULL,
    [PasswordHash] [nvarchar](255) NOT NULL,
    [Email] [nvarchar](100) NULL,
    [FullName] [nvarchar](150) NULL,
    [PhoneNumber] [nvarchar](20) NULL,
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [RoleId] [int] NOT NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    [PasswordResetToken] [nvarchar](100) NULL,
    [ResetTokenExpiry] [datetime2](7) NULL,
    CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED ([UserId] ASC),
    CONSTRAINT [UQ_Users_Username] UNIQUE ([Username]),
    CONSTRAINT [UQ_Users_Email] UNIQUE ([Email]),
    CONSTRAINT [UQ_Users_PhoneNumber] UNIQUE ([PhoneNumber]),
    CONSTRAINT [FK_Users_Roles] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Roles] ([RoleId])
)
GO

-- ==================================================
--          CUSTOMERS TABLE
-- ==================================================
CREATE TABLE [dbo].[Customers](
    [CustomerId] [int] IDENTITY(1,1) NOT NULL,
    [UserId] [int] NOT NULL,
    [DateOfBirth] [date] NULL,
    [Gender] [nvarchar](10) NULL,
    [Address] [nvarchar](255) NULL,
    [LoyaltyPoints] [int] NOT NULL DEFAULT 0,
    [PreferredSeating] [nvarchar](50) NULL,
    [DietaryRestrictions] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Customers] PRIMARY KEY CLUSTERED ([CustomerId] ASC),
    CONSTRAINT [FK_Customers_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserId]) ON DELETE CASCADE
)
GO

-- ==================================================
--          STAFF INFO TABLE
-- ==================================================
CREATE TABLE [dbo].[StaffInfo](
    [StaffId] [int] IDENTITY(1,1) NOT NULL,
    [UserId] [int] NOT NULL,
    [EmployeeId] [nvarchar](20) NOT NULL,
    [Department] [nvarchar](50) NULL,
    [Position] [nvarchar](50) NULL,
    [HireDate] [date] NOT NULL,
    [Salary] [decimal](18,2) NULL,
    [EmergencyContact] [nvarchar](100) NULL,
    [EmergencyPhone] [nvarchar](20) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_StaffInfo] PRIMARY KEY CLUSTERED ([StaffId] ASC),
    CONSTRAINT [UQ_StaffInfo_EmployeeId] UNIQUE ([EmployeeId]),
    CONSTRAINT [FK_StaffInfo_Users] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserId]) ON DELETE CASCADE
)
GO

-- ==================================================
--          TABLES TABLE
-- ==================================================
CREATE TABLE [dbo].[Tables](
    [TableId] [int] IDENTITY(1,1) NOT NULL,
    [TableNumber] [nvarchar](20) NOT NULL,
    [Capacity] [int] NOT NULL DEFAULT 4,
    [Area] [nvarchar](50) NULL,
    [Location] [nvarchar](100) NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'AVAILABLE',
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [AllowOnlineBooking] [bit] NOT NULL DEFAULT 1,
    [LastCheckInTime] [datetime2](7) NULL,
    [CurrentBillId] [int] NULL,
    [NumOccupants] [int] NOT NULL DEFAULT 0,
    [PositionX] [int] NOT NULL DEFAULT 0,
    [PositionY] [int] NOT NULL DEFAULT 0,
    [StatusChangedAt] [datetime2](7) NULL,
    [OrderCode] [nvarchar](10) NULL,
    [ReservedOrderCodes] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Tables] PRIMARY KEY CLUSTERED ([TableId] ASC),
    CONSTRAINT [UQ_Tables_TableNumber] UNIQUE ([TableNumber])
)
GO

-- ==================================================
--          TABLE STATUS HISTORY TABLE
-- ==================================================
CREATE TABLE [dbo].[TableStatusHistory](
    [HistoryId] [int] IDENTITY(1,1) NOT NULL,
    [TableId] [int] NOT NULL,
    [PreviousStatus] [nvarchar](50) NULL,
    [NewStatus] [nvarchar](50) NOT NULL,
    [ChangedBy] [int] NULL,
    [ChangedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [Notes] [nvarchar](255) NULL,
    CONSTRAINT [PK_TableStatusHistory] PRIMARY KEY CLUSTERED ([HistoryId] ASC),
    CONSTRAINT [FK_TableStatusHistory_Tables] FOREIGN KEY ([TableId]) REFERENCES [dbo].[Tables] ([TableId]) ON DELETE CASCADE,
    CONSTRAINT [FK_TableStatusHistory_Users] FOREIGN KEY ([ChangedBy]) REFERENCES [dbo].[Users] ([UserId])
)
GO

-- ==================================================
--          BOOKINGS TABLE
-- ==================================================
CREATE TABLE [dbo].[Bookings](
    [BookingId] [int] IDENTITY(1,1) NOT NULL,
    [BookingCode] [nvarchar](20) NOT NULL,
    [CustomerId] [int] NOT NULL,
    [TableId] [int] NULL,
    [BookingDate] [date] NOT NULL,
    [BookingTime] [time](7) NOT NULL,
    [Duration] [int] NOT NULL DEFAULT 120,
    [NumGuests] [int] NOT NULL DEFAULT 2,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'PENDING',
    [SpecialRequests] [nvarchar](500) NULL,
    [ContactPhone] [nvarchar](20) NOT NULL,
    [ContactEmail] [nvarchar](100) NULL,
    [CustomerName] [nvarchar](150) NOT NULL,
    [Notes] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    [ConfirmedAt] [datetime2](7) NULL,
    [CancelledAt] [datetime2](7) NULL,
    [CancellationReason] [nvarchar](255) NULL,
    CONSTRAINT [PK_Bookings] PRIMARY KEY CLUSTERED ([BookingId] ASC),
    CONSTRAINT [UQ_Bookings_BookingCode] UNIQUE ([BookingCode]),
    CONSTRAINT [FK_Bookings_Customers] FOREIGN KEY ([CustomerId]) REFERENCES [dbo].[Customers] ([CustomerId]),
    CONSTRAINT [FK_Bookings_Tables] FOREIGN KEY ([TableId]) REFERENCES [dbo].[Tables] ([TableId])
)
GO

-- ==================================================
--          CATEGORIES TABLE
-- ==================================================
CREATE TABLE [dbo].[Categories](
    [CategoryId] [int] IDENTITY(1,1) NOT NULL,
    [CategoryName] [nvarchar](100) NOT NULL,
    [Description] [nvarchar](500) NULL,
    [ImageUrl] [nvarchar](255) NULL,
    [DisplayOrder] [int] NOT NULL DEFAULT 0,
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Categories] PRIMARY KEY CLUSTERED ([CategoryId] ASC)
)
GO

-- ==================================================
--          MENU ITEMS TABLE
-- ==================================================
CREATE TABLE [dbo].[MenuItems](
    [MenuItemId] [int] IDENTITY(1,1) NOT NULL,
    [ItemName] [nvarchar](150) NOT NULL,
    [Description] [nvarchar](1000) NULL,
    [Price] [decimal](18,2) NOT NULL,
    [CategoryId] [int] NOT NULL,
    [ImageUrl] [nvarchar](255) NULL,
    [IsAvailable] [bit] NOT NULL DEFAULT 1,
    [IsPopular] [bit] NOT NULL DEFAULT 0,
    [IsSpicy] [bit] NOT NULL DEFAULT 0,
    [IsVegetarian] [bit] NOT NULL DEFAULT 0,
    [Allergens] [nvarchar](500) NULL,
    [NutritionInfo] [nvarchar](500) NULL,
    [PreparationTime] [int] NOT NULL DEFAULT 15,
    [DisplayOrder] [int] NOT NULL DEFAULT 0,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_MenuItems] PRIMARY KEY CLUSTERED ([MenuItemId] ASC),
    CONSTRAINT [FK_MenuItems_Categories] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[Categories] ([CategoryId])
)
GO

-- ==================================================
--          COMBOS TABLE
-- ==================================================
CREATE TABLE [dbo].[Combos](
    [ComboId] [int] IDENTITY(1,1) NOT NULL,
    [ComboName] [nvarchar](150) NOT NULL,
    [Description] [nvarchar](1000) NULL,
    [Price] [decimal](18,2) NOT NULL,
    [ImageUrl] [nvarchar](255) NULL,
    [IsAvailable] [bit] NOT NULL DEFAULT 1,
    [IsPopular] [bit] NOT NULL DEFAULT 0,
    [Serves] [int] NOT NULL DEFAULT 2,
    [DisplayOrder] [int] NOT NULL DEFAULT 0,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Combos] PRIMARY KEY CLUSTERED ([ComboId] ASC)
)
GO

-- ==================================================
--          COMBO MENU ITEMS TABLE
-- ==================================================
CREATE TABLE [dbo].[ComboMenuItems](
    [ComboId] [int] NOT NULL,
    [MenuItemId] [int] NOT NULL,
    [Quantity] [int] NOT NULL DEFAULT 1,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_ComboMenuItems] PRIMARY KEY CLUSTERED ([ComboId] ASC, [MenuItemId] ASC),
    CONSTRAINT [FK_ComboMenuItems_Combos] FOREIGN KEY ([ComboId]) REFERENCES [dbo].[Combos] ([ComboId]) ON DELETE CASCADE,
    CONSTRAINT [FK_ComboMenuItems_MenuItems] FOREIGN KEY ([MenuItemId]) REFERENCES [dbo].[MenuItems] ([MenuItemId]) ON DELETE CASCADE
)
GO

-- ==================================================
--          ORDERS TABLE
-- ==================================================
CREATE TABLE [dbo].[Orders](
    [OrderId] [int] IDENTITY(1,1) NOT NULL,
    [OrderCode] [nvarchar](20) NOT NULL,
    [TableId] [int] NOT NULL,
    [CustomerId] [int] NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'PENDING',
    [TotalAmount] [decimal](18,2) NOT NULL DEFAULT 0,
    [Notes] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    [CompletedAt] [datetime2](7) NULL,
    [CreatedBy] [int] NOT NULL,
    [Priority] [int] NOT NULL DEFAULT 0,
    CONSTRAINT [PK_Orders] PRIMARY KEY CLUSTERED ([OrderId] ASC),
    CONSTRAINT [UQ_Orders_OrderCode] UNIQUE ([OrderCode]),
    CONSTRAINT [FK_Orders_Tables] FOREIGN KEY ([TableId]) REFERENCES [dbo].[Tables] ([TableId]),
    CONSTRAINT [FK_Orders_Customers] FOREIGN KEY ([CustomerId]) REFERENCES [dbo].[Customers] ([CustomerId]),
    CONSTRAINT [FK_Orders_Users] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserId])
)
GO

-- ==================================================
--          ORDER ITEMS TABLE
-- ==================================================
CREATE TABLE [dbo].[OrderItems](
    [OrderItemId] [int] IDENTITY(1,1) NOT NULL,
    [OrderId] [int] NOT NULL,
    [MenuItemId] [int] NULL,
    [ComboId] [int] NULL,
    [Quantity] [int] NOT NULL DEFAULT 1,
    [UnitPrice] [decimal](18,2) NOT NULL,
    [TotalPrice] [decimal](18,2) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'PENDING',
    [SpecialInstructions] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    [PreparedAt] [datetime2](7) NULL,
    [ServedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_OrderItems] PRIMARY KEY CLUSTERED ([OrderItemId] ASC),
    CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY ([OrderId]) REFERENCES [dbo].[Orders] ([OrderId]) ON DELETE CASCADE,
    CONSTRAINT [FK_OrderItems_MenuItems] FOREIGN KEY ([MenuItemId]) REFERENCES [dbo].[MenuItems] ([MenuItemId]),
    CONSTRAINT [FK_OrderItems_Combos] FOREIGN KEY ([ComboId]) REFERENCES [dbo].[Combos] ([ComboId])
)
GO

-- ==================================================
--          BILLS TABLE
-- ==================================================
CREATE TABLE [dbo].[Bills](
    [BillId] [int] IDENTITY(1,1) NOT NULL,
    [BillCode] [nvarchar](50) NOT NULL,
    [TableId] [int] NOT NULL,
    [CustomerId] [int] NULL,
    [StaffUserId] [int] NOT NULL,
    [PaymentStaffUserId] [int] NULL,
    [BookingId] [int] NULL,
    [NumGuests] [int] NOT NULL DEFAULT 1,
    [SubTotal] [decimal](18,2) NOT NULL DEFAULT 0,
    [VoucherDiscount] [decimal](18,2) NOT NULL DEFAULT 0,
    [PromotionDiscount] [decimal](18,2) NOT NULL DEFAULT 0,
    [VatRate] [decimal](5,2) NOT NULL DEFAULT 8.00,
    [VatAmount] [decimal](18,2) NOT NULL DEFAULT 0,
    [ServiceChargeRate] [decimal](5,2) NOT NULL DEFAULT 5.00,
    [ServiceChargeAmount] [decimal](18,2) NOT NULL DEFAULT 0,
    [TotalAmount] [decimal](18,2) NOT NULL DEFAULT 0,
    [PaidAmount] [decimal](18,2) NULL,
    [ChangeAmount] [decimal](18,2) NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'UNPAID',
    [PaymentStatus] [nvarchar](50) NOT NULL DEFAULT 'PENDING',
    [PaymentMethod] [nvarchar](50) NULL,
    [PaymentDetails] [nvarchar](max) NULL,
    [AppliedVoucherCode] [nvarchar](50) NULL,
    [AppliedPromotionId] [int] NULL,
    [AppliedPromotions] [nvarchar](max) NULL,
    [Notes] [nvarchar](max) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [PaidAt] [datetime2](7) NULL,
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Bills] PRIMARY KEY CLUSTERED ([BillId] ASC),
    CONSTRAINT [UQ_Bills_BillCode] UNIQUE ([BillCode]),
    CONSTRAINT [FK_Bills_Tables] FOREIGN KEY ([TableId]) REFERENCES [dbo].[Tables] ([TableId]),
    CONSTRAINT [FK_Bills_Customers] FOREIGN KEY ([CustomerId]) REFERENCES [dbo].[Customers] ([CustomerId]),
    CONSTRAINT [FK_Bills_StaffUsers] FOREIGN KEY ([StaffUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_Bills_PaymentStaffUsers] FOREIGN KEY ([PaymentStaffUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_Bills_Bookings] FOREIGN KEY ([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId])
)
GO

-- ==================================================
--          BILL ITEMS TABLE
-- ==================================================
CREATE TABLE [dbo].[BillItems](
    [BillItemId] [int] IDENTITY(1,1) NOT NULL,
    [BillId] [int] NOT NULL,
    [MenuItemId] [int] NULL,
    [ComboId] [int] NULL,
    [ItemName] [nvarchar](150) NOT NULL,
    [Quantity] [int] NOT NULL DEFAULT 1,
    [UnitPrice] [decimal](18,2) NOT NULL,
    [TotalPrice] [decimal](18,2) NOT NULL,
    [SpecialInstructions] [nvarchar](500) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_BillItems] PRIMARY KEY CLUSTERED ([BillItemId] ASC),
    CONSTRAINT [FK_BillItems_Bills] FOREIGN KEY ([BillId]) REFERENCES [dbo].[Bills] ([BillId]) ON DELETE CASCADE,
    CONSTRAINT [FK_BillItems_MenuItems] FOREIGN KEY ([MenuItemId]) REFERENCES [dbo].[MenuItems] ([MenuItemId]),
    CONSTRAINT [FK_BillItems_Combos] FOREIGN KEY ([ComboId]) REFERENCES [dbo].[Combos] ([ComboId])
)
GO

-- ==================================================
--          BILL ORDERS TABLE
-- ==================================================
CREATE TABLE [dbo].[BillOrders](
    [BillId] [int] NOT NULL,
    [OrderId] [int] NOT NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_BillOrders] PRIMARY KEY CLUSTERED ([BillId] ASC, [OrderId] ASC),
    CONSTRAINT [FK_BillOrders_Bills] FOREIGN KEY ([BillId]) REFERENCES [dbo].[Bills] ([BillId]) ON DELETE CASCADE,
    CONSTRAINT [FK_BillOrders_Orders] FOREIGN KEY ([OrderId]) REFERENCES [dbo].[Orders] ([OrderId]) ON DELETE CASCADE
)
GO

-- ==================================================
--          PROMOTIONS TABLE
-- ==================================================
CREATE TABLE [dbo].[Promotions](
    [PromotionId] [int] IDENTITY(1,1) NOT NULL,
    [PromotionName] [nvarchar](150) NOT NULL,
    [Description] [nvarchar](1000) NULL,
    [PromotionType] [nvarchar](50) NOT NULL,
    [DiscountValue] [decimal](18,2) NOT NULL,
    [DiscountPercentage] [decimal](5,2) NULL,
    [MinOrderAmount] [decimal](18,2) NULL,
    [MaxDiscountAmount] [decimal](18,2) NULL,
    [StartDate] [datetime2](7) NOT NULL,
    [EndDate] [datetime2](7) NOT NULL,
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [UsageLimit] [int] NULL,
    [UsedCount] [int] NOT NULL DEFAULT 0,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Promotions] PRIMARY KEY CLUSTERED ([PromotionId] ASC)
)
GO

-- ==================================================
--          VOUCHERS TABLE
-- ==================================================
CREATE TABLE [dbo].[Vouchers](
    [VoucherId] [int] IDENTITY(1,1) NOT NULL,
    [VoucherCode] [nvarchar](50) NOT NULL,
    [VoucherName] [nvarchar](150) NOT NULL,
    [Description] [nvarchar](1000) NULL,
    [VoucherType] [nvarchar](50) NOT NULL,
    [DiscountValue] [decimal](18,2) NOT NULL,
    [DiscountPercentage] [decimal](5,2) NULL,
    [MinOrderAmount] [decimal](18,2) NULL,
    [MaxDiscountAmount] [decimal](18,2) NULL,
    [StartDate] [datetime2](7) NOT NULL,
    [EndDate] [datetime2](7) NOT NULL,
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [UsageLimit] [int] NULL,
    [UsedCount] [int] NOT NULL DEFAULT 0,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Vouchers] PRIMARY KEY CLUSTERED ([VoucherId] ASC),
    CONSTRAINT [UQ_Vouchers_VoucherCode] UNIQUE ([VoucherCode])
)
GO

-- ==================================================
--          REVIEWS TABLE
-- ==================================================
CREATE TABLE [dbo].[Reviews](
    [ReviewId] [int] IDENTITY(1,1) NOT NULL,
    [CustomerId] [int] NOT NULL,
    [BookingId] [int] NULL,
    [OrderId] [int] NULL,
    [Rating] [int] NOT NULL,
    [Title] [nvarchar](200) NULL,
    [Comment] [nvarchar](2000) NULL,
    [IsVerified] [bit] NOT NULL DEFAULT 0,
    [IsPublic] [bit] NOT NULL DEFAULT 1,
    [Response] [nvarchar](1000) NULL,
    [ResponseBy] [int] NULL,
    [ResponseAt] [datetime2](7) NULL,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_Reviews] PRIMARY KEY CLUSTERED ([ReviewId] ASC),
    CONSTRAINT [CK_Reviews_Rating] CHECK ([Rating] >= 1 AND [Rating] <= 5),
    CONSTRAINT [FK_Reviews_Customers] FOREIGN KEY ([CustomerId]) REFERENCES [dbo].[Customers] ([CustomerId]),
    CONSTRAINT [FK_Reviews_Bookings] FOREIGN KEY ([BookingId]) REFERENCES [dbo].[Bookings] ([BookingId]),
    CONSTRAINT [FK_Reviews_Orders] FOREIGN KEY ([OrderId]) REFERENCES [dbo].[Orders] ([OrderId]),
    CONSTRAINT [FK_Reviews_ResponseBy] FOREIGN KEY ([ResponseBy]) REFERENCES [dbo].[Users] ([UserId])
)
GO

-- ==================================================
--          RESTAURANT CONFIGURATIONS TABLE
-- ==================================================
CREATE TABLE [dbo].[RestaurantConfigurations](
    [ConfigId] [int] IDENTITY(1,1) NOT NULL,
    [ConfigKey] [nvarchar](100) NOT NULL,
    [ConfigValue] [nvarchar](max) NOT NULL,
    [Description] [nvarchar](500) NULL,
    [ConfigType] [nvarchar](50) NOT NULL DEFAULT 'STRING',
    [IsActive] [bit] NOT NULL DEFAULT 1,
    [CreatedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] [datetime2](7) NULL,
    CONSTRAINT [PK_RestaurantConfigurations] PRIMARY KEY CLUSTERED ([ConfigId] ASC),
    CONSTRAINT [UQ_RestaurantConfigurations_ConfigKey] UNIQUE ([ConfigKey])
)
GO

-- ==================================================
--          TABLE ASSISTANCE REQUESTS TABLE
-- ==================================================
CREATE TABLE [dbo].[TableAssistanceRequests](
    [RequestId] [int] IDENTITY(1,1) NOT NULL,
    [TableId] [int] NOT NULL,
    [RequestType] [nvarchar](50) NOT NULL,
    [Status] [nvarchar](50) NOT NULL DEFAULT 'PENDING',
    [Description] [nvarchar](500) NULL,
    [RequestedAt] [datetime2](7) NOT NULL DEFAULT GETDATE(),
    [AssignedTo] [int] NULL,
    [CompletedAt] [datetime2](7) NULL,
    [Notes] [nvarchar](500) NULL,
    CONSTRAINT [PK_TableAssistanceRequests] PRIMARY KEY CLUSTERED ([RequestId] ASC),
    CONSTRAINT [FK_TableAssistanceRequests_Tables] FOREIGN KEY ([TableId]) REFERENCES [dbo].[Tables] ([TableId]),
    CONSTRAINT [FK_TableAssistanceRequests_Staff] FOREIGN KEY ([AssignedTo]) REFERENCES [dbo].[Users] ([UserId])
)
GO

-- ==================================================
--          INSERT DEFAULT DATA
-- ==================================================

-- Insert Roles
INSERT INTO [dbo].[Roles] ([RoleName], [Description]) VALUES
('ROLE_ADMIN', 'Quản trị viên hệ thống'),
('ROLE_STAFF', 'Nhân viên nhà hàng'),
('ROLE_CUSTOMER', 'Khách hàng')
GO

-- Insert default admin user (password: admin123)
INSERT INTO [dbo].[Users] ([Username], [PasswordHash], [Email], [FullName], [PhoneNumber], [RoleId]) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'admin@seafoodhotpot.com', 'Administrator', '0123456789', 1)
GO

-- Insert Categories
INSERT INTO [dbo].[Categories] ([CategoryName], [Description], [DisplayOrder]) VALUES
('Lẩu Hải Sản', 'Các loại lẩu hải sản tươi ngon', 1),
('Hải Sản Tươi', 'Hải sản tươi sống', 2),
('Rau Củ Quả', 'Rau củ quả tươi cho lẩu', 3),
('Nước Lẩu', 'Các loại nước lẩu đặc biệt', 4),
('Đồ Uống', 'Nước uống và đồ giải khát', 5),
('Tráng Miệng', 'Các món tráng miệng', 6)
GO

-- Insert sample menu items
INSERT INTO [dbo].[MenuItems] ([ItemName], [Description], [Price], [CategoryId], [IsPopular], [IsSpicy], [PreparationTime]) VALUES
('Lẩu Tôm Hùm', 'Lẩu tôm hùm tươi ngon với nước dùng đậm đà', 450000, 1, 1, 0, 20),
('Lẩu Cua Hoàng Đế', 'Lẩu cua hoàng đế Alaska tươi ngon', 380000, 1, 1, 0, 25),
('Lẩu Hải Sản Tổng Hợp', 'Lẩu hải sản đa dạng với tôm, cua, mực, cá', 320000, 1, 0, 1, 15),
('Tôm Hùm Sống', 'Tôm hùm tươi sống', 280000, 2, 1, 0, 10),
('Cua Hoàng Đế Sống', 'Cua hoàng đế Alaska tươi sống', 250000, 2, 1, 0, 10),
('Mực Tươi', 'Mực tươi cắt lát', 120000, 2, 0, 0, 5),
('Rau Muống', 'Rau muống tươi', 25000, 3, 0, 0, 2),
('Bắp Cải', 'Bắp cải tươi', 20000, 3, 0, 0, 2),
('Nước Lẩu Thái', 'Nước lẩu Thái chua cay', 50000, 4, 1, 1, 5),
('Nước Lẩu Kim Chi', 'Nước lẩu kim chi Hàn Quốc', 45000, 4, 0, 1, 5),
('Coca Cola', 'Nước ngọt có gas', 15000, 5, 0, 0, 1),
('Trà Đá', 'Trà đá truyền thống', 10000, 5, 0, 0, 1),
('Kem Dừa', 'Kem dừa tươi', 25000, 6, 0, 0, 3),
('Chè Đậu Đỏ', 'Chè đậu đỏ truyền thống', 20000, 6, 0, 0, 5)
GO

-- Insert sample combos
INSERT INTO [dbo].[Combos] ([ComboName], [Description], [Price], [Serves], [IsPopular]) VALUES
('Combo Lẩu Hải Sản 2 Người', 'Lẩu hải sản + 2 loại hải sản + rau + nước uống', 580000, 2, 1),
('Combo Lẩu Hải Sản 4 Người', 'Lẩu hải sản + 4 loại hải sản + rau + nước uống', 980000, 4, 1),
('Combo Lẩu Tôm Hùm 2 Người', 'Lẩu tôm hùm + tôm hùm + rau + nước uống', 680000, 2, 0)
GO

-- Insert sample tables
INSERT INTO [dbo].[Tables] ([TableNumber], [Capacity], [Area], [Location], [PositionX], [PositionY]) VALUES
('T001', 2, 'Tầng 1', 'Gần cửa sổ', 100, 100),
('T002', 4, 'Tầng 1', 'Giữa nhà hàng', 200, 100),
('T003', 6, 'Tầng 1', 'Gần quầy bar', 300, 100),
('T004', 2, 'Tầng 2', 'Góc yên tĩnh', 100, 200),
('T005', 4, 'Tầng 2', 'Gần ban công', 200, 200),
('T006', 8, 'Tầng 2', 'Phòng VIP', 300, 200)
GO

-- Insert restaurant configurations
INSERT INTO [dbo].[RestaurantConfigurations] ([ConfigKey], [ConfigValue], [Description], [ConfigType]) VALUES
('RESTAURANT_NAME', 'Hải Sản Lẩu Hoàng Gia', 'Tên nhà hàng', 'STRING'),
('RESTAURANT_ADDRESS', '123 Đường Hải Sản, Quận 1, TP.HCM', 'Địa chỉ nhà hàng', 'STRING'),
('RESTAURANT_PHONE', '0123456789', 'Số điện thoại nhà hàng', 'STRING'),
('RESTAURANT_EMAIL', 'info@seafoodhotpot.com', 'Email nhà hàng', 'STRING'),
('VAT_RATE', '10', 'Thuế VAT (%)', 'NUMBER'),
('SERVICE_CHARGE_RATE', '5', 'Phí phục vụ (%)', 'NUMBER'),
('BOOKING_ADVANCE_HOURS', '2', 'Số giờ đặt trước tối thiểu', 'NUMBER'),
('MAX_BOOKING_DURATION', '180', 'Thời gian đặt bàn tối đa (phút)', 'NUMBER')
GO

PRINT 'Database SeafoodHotpot created successfully!'
GO
