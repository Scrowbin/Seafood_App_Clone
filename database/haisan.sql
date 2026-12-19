-- Tạo cơ sở dữ liệu và dữ liệu mẫu. Chạy toàn bộ file trong SSMS hoặc sqlcmd.
-- File này dùng GETDATE() nên lô hàng và voucher mẫu luôn còn hạn khi vừa tạo.
CREATE DATABASE haisan;
GO
USE haisan;
GO

-- ====== NHÂN VIÊN
CREATE TABLE Employee (
    EmployeeId CHAR(6) PRIMARY KEY,
    EmployeeName NVARCHAR(30) NOT NULL,
    Phone VARCHAR(12) NOT NULL,
    Email VARCHAR(30) UNIQUE,
    Gender NVARCHAR(3) NOT NULL CHECK (Gender = N'Nam' OR Gender = N'Nữ') DEFAULT N'Nam',
    Status NVARCHAR(10) NOT NULL CHECK (Status = 'active' OR Status = 'inactive') DEFAULT 'active',
    RoleName VARCHAR(6) NOT NULL CHECK (RoleName = 'admin' OR RoleName = 'sale'),
    Address NVARCHAR(50) NOT NULL,
    Avatar VARCHAR(30),
    DateOfBirth DATE NOT NULL
);

-- Dữ liệu mẫu, không phải người thật
INSERT INTO Employee VALUES
('Emp01', N'Quản Lý Mẫu',  '0900000001', 'demo_admin@example.com', N'Nam', 'active', 'admin', N'Địa chỉ mẫu 1', 'default-avatar.png', '2000-01-01'),
('Emp02', N'Nhân Viên Mẫu', '0900000002', 'demo_sale@example.com',  N'Nữ',  'active', 'sale',  N'Địa chỉ mẫu 2', 'default-avatar.png', '2000-01-02');

 ---===== TÀI KHOAN ĐĂNG NHẬP
Create table Account(
	EmployeeId CHAR(6) Primary key,
	Username CHAR(20) NOT NULL UNIQUE,
	Password Varchar(255) NOT NULL, --hashed
    FOREIGN KEY (EmployeeId) REFERENCES Employee(EmployeeId)	
) 

-- Tài khoản demo: demo_admin / Admin@123 và demo_sale / Sale@123
INSERT INTO Account VALUES
('Emp01', 'demo_admin', 'e86f78a8a3caf0b60d8e74e5942aa6d86dc150cd3c03338aef25b7d2d7e3acc7'),
('Emp02', 'demo_sale',  '4b74a4325c4cdc21c89c772c9a471091cc49a2651cf06391bbdd1cd61deb0342');


-- ===== KHÁCH HÀNG
CREATE TABLE Customer (
    CustomerId CHAR(10) PRIMARY KEY,
    CustomerName NVARCHAR(30) NOT NULL,
    Phone VARCHAR(12) UNIQUE NOT NULL,
    LoyaltyPoint INT NOT NULL --/100 cho hoa don's amount
); 
 

-- ======= DANH  MỤC
CREATE TABLE Category (
    CategoryId CHAR(15) PRIMARY KEY,
    CategoryName NVARCHAR(20) NOT NULL
);
Insert into Category Values
('Fish', N'Cá'),
('Crab', N'Cua')

  INSERT INTO Category VALUES
('Shrimp', N'Tôm'),
('Snail', N'Ốc'),
('Clam', N'Nghêu'),
('Squid', N'Mực'),
('Lobst', N'Tôm hùm');


-- ======= NHÀ CUNG CẤP
CREATE TABLE Supplier (
    SupplierId CHAR(6) PRIMARY KEY,
    SupplierName NVARCHAR(30) NOT NULL,
    Phone VARCHAR(12) NOT NULL,
    Email VARCHAR(30) NOT NULL UNIQUE
);
Insert into Supplier Values
('Sup001', N'Nhà cung cấp A', '0900000011', 'supplier_a@example.com'),
('Sup002', N'Nhà cung cấp B', '0900000012', 'supplier_b@example.com')


-- ===== SẢN PHẨM
CREATE TABLE Products (
    ProductId CHAR(20) NOT NULL PRIMARY KEY,
    CategoryId CHAR(15) NOT NULL,
    ProductName NVARCHAR(50) NOT NULL,
    RetailPrice INT NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE() NOT NULL,
    Unit NVARCHAR(10) NOT NULL, 
    FOREIGN KEY (CategoryId) REFERENCES Category(CategoryId),
);


-- ======
-- don nhap
CREATE TABLE Import (
    ImportId CHAR(20) PRIMARY KEY,
    SupplierId CHAR(6) NOT NULL,
    ImportDate DATETIME DEFAULT GETDATE() NOT NULL,
    NumOfProducts INT,--số loại nhập
	FOREIGN KEY (SupplierId) REFERENCES Supplier(SupplierId)
);

-- chi tiet don nhap
-- ======
CREATE TABLE ImportDetail ( --day la lo hang chu ko phai chi tiet nhap hang
    ProductId CHAR(20) NOT NULL,
    ImportId CHAR(20) NOT NULL,
    Quantity DECIMAL(10, 3) NOT NULL,--so luong nhap
    Remaining DECIMAL(10, 3) NOT NULL,--so luong con lai
    Expire DATE NOT NULL,
    PurchasePrice INT NOT NULL,
    PRIMARY KEY (ProductId, ImportId),
    FOREIGN KEY (ImportId) REFERENCES Import(ImportId),
    FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);

--- ======= SANN PHẨM HẾT HẠN 
CREATE TABLE ExpireProduct (--neu ma het thi bo qua ban nay
    ExpireProductId CHAR(10) NOT NULL PRIMARY KEY,
    ProductId CHAR(20) NOT NULL,
    ImportId CHAR(20) NOT NULL,
    Quantity DECIMAL(10, 3) NOT NULL,--so luong mat
    TotalLoss INT NOT NULL,--tien mat
    ExpiredDate DATE NOT NULL,  --  ngay loai bo san phamar
    FOREIGN KEY (ProductId,ImportId) REFERENCES ImportDetail(ProductId,ImportId)
);



-- ===== CHUONG TRINH KHUYEN MÃI 
CREATE TABLE Voucher (
    VoucherId CHAR(10) PRIMARY KEY, 
    VoucherName NVARCHAR(50) NOT NULL,
    ReleaseDate DATE NOT NULL,        -- bắt đầu áp dụng từ
    Expire DATE NOT NULL,
    ApplyAmount INT NOT NULL,         -- áp dụng cho đơn từ
    MaxApply INT NOT NULL,            -- giảm giá tối đa bao nhiêu VND
    DiscountValue INT NOT NULL,       -- giảm bao nhiêu
    IsCash BIT NOT NULL,              -- giảm tiền hay %
    IsDebuted BIT default 0,          -- voucher này ra mắt chưa
	IsDeactivated BIT default 0,	  -- voucher này có bị bô hiệu hóa bởi ng dùng hay ko
    IsActive AS (
        CASE 
            WHEN IsDebuted = 1 AND IsDeactivated = 0 AND GETDATE() >= ReleaseDate AND GETDATE() <= Expire THEN 1 
            ELSE 0 
        END
    ) -- này check coi có trong ngày ko lun với ra mắt chưa để bik coi nó đang hoạt động ko
);


-- ======= HÓA ĐƠN
CREATE TABLE Orders (   
    OrderId CHAR(12) NOT NULL PRIMARY KEY,
    CustomerId CHAR(10) NOT NULL,
    EmployeeId CHAR(6) NOT NULL,
    VoucherId CHAR(10),	--so tien khuyen mai
    CreatedAt DATETIME DEFAULT GETDATE(),
    TotalAmount INT NOT NULL,--tong tien suy diễn
    ReceivedAmount INT NOT NULL,--tien nhan
    UsedPoint INT,--khach hang su dung bao nhieu
    PaymentMethod NVARCHAR(12) NOT NULL,
    FOREIGN KEY (CustomerId) REFERENCES Customer(CustomerId),
    FOREIGN KEY (EmployeeId) REFERENCES Employee(EmployeeId),
    FOREIGN KEY (VoucherId) REFERENCES Voucher(VoucherId)
);

-- ===== CHI TIET HOA DON
CREATE TABLE OrderDetail (
    OrderId CHAR(12) NOT NULL,
    ProductId CHAR(20) NOT NULL,
    RetailPrice INT NOT NULL,
	ImportId CHAR(20) NOT NULL,
    Amount DECIMAL(10, 3) NOT NULL,
    FOREIGN KEY (ProductId,ImportId) REFERENCES ImportDetail(ProductId,ImportId),
    FOREIGN KEY (OrderId) REFERENCES Orders(OrderId)
);


INSERT INTO Voucher (VoucherId, VoucherName, ReleaseDate, Expire, ApplyAmount, MaxApply, DiscountValue, IsCash, IsDebuted, IsDeactivated)
VALUES 
-- Đã ra mắt, đang hoạt động
('V250401C01', N'Giảm tiền mùa hè', DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), DATEADD(DAY, 20, CAST(GETDATE() AS DATE)), 500000, 100000, 50000, 1, 1, 0),
('V250401P01', N'Giảm 10% cho đơn lớn', DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), DATEADD(DAY, 50, CAST(GETDATE() AS DATE)), 300000, 80000, 10, 0, 1, 0),

-- Chưa ra mắt (trong tương lai)
('V250501C01', N'Ưu đãi ngày Quốc tế Lao động', DATEADD(DAY, 20, CAST(GETDATE() AS DATE)), DATEADD(DAY, 50, CAST(GETDATE() AS DATE)), 400000, 90000, 40000, 1, 0, 0),
('V250515P01', N'Giảm giá tháng 5', DATEADD(DAY, 34, CAST(GETDATE() AS DATE)), DATEADD(DAY, 65, CAST(GETDATE() AS DATE)), 200000, 70000, 15, 0, 0, 0),

-- Đã ra mắt, đang hoạt động
('V250410C01', N'Ưu đãi đầu tháng 4', DATEADD(DAY, -1, CAST(GETDATE() AS DATE)), DATEADD(DAY, 29, CAST(GETDATE() AS DATE)), 250000, 50000, 30000, 1, 1, 0),
('V250410P02', N'Giảm 5% cho đơn ăn trưa', DATEADD(DAY, -1, CAST(GETDATE() AS DATE)), DATEADD(DAY, 29, CAST(GETDATE() AS DATE)), 150000, 40000, 5, 0, 1, 0);



-- SAN phẩm
INSERT INTO Products (ProductId, CategoryId, ProductName, RetailPrice, CreatedAt, Unit) VALUES
('Fish0002',  'Fish', N'Cá kình', 120000, GETDATE(), N'kg'),
('Fish0003', 'Fish',     N'Cá bống mú', 95000, GETDATE(), N'kg'),
('Crab0002', 'Crab',     N'Cua biển', 160000, GETDATE(), N'kg'),
('Shrimp0001', 'Shrimp',   N'Tôm sú', 190000, GETDATE(), N'kg'),
('Snail0001', 'Snail',   N'Ốc hương', 100000, GETDATE(), N'kg'),
('Clam0001', 'Clam',   N'Nghêu trắng', 60000, GETDATE(), N'kg'),
('Squid0001', 'Squid',   N'Mực ống', 140000, GETDATE(), N'kg'),
('Lobst0001','Lobst',   N'Tôm hùm Alaska', 650000, GETDATE(), N'kg');


-- THEM DỮ LIỆU NHẬP HÀNG
INSERT INTO Import (ImportId, SupplierId, ImportDate, NumOfProducts) VALUES
('IMP00004', 'Sup001', GETDATE(), 3),
('IMP00005', 'Sup001', GETDATE(), 3),
('IMP00006', 'Sup001',GETDATE(), 1);

---===lô hàng gồm các sản phẩm 
INSERT INTO ImportDetail (ProductId, ImportId, Quantity, Remaining, Expire, PurchasePrice) VALUES
('Fish0002', 'IMP00004', 30, 30, DATEADD(DAY, 10, CAST(GETDATE() AS DATE)), 100000),
('Fish0003', 'IMP00004', 30, 30, DATEADD(DAY, 10, CAST(GETDATE() AS DATE)), 70000),
('Crab0002', 'IMP00004', 20, 20, DATEADD(DAY, 12, CAST(GETDATE() AS DATE)), 120000),

('Shrimp0001', 'IMP00005', 25, 25, DATEADD(DAY, 30, CAST(GETDATE() AS DATE)), 150000),
('Snail0001', 'IMP00005', 40, 40, DATEADD(DAY, 40, CAST(GETDATE() AS DATE)), 80000),
('Clam0001', 'IMP00005', 50, 50, DATEADD(DAY, 25, CAST(GETDATE() AS DATE)), 40000),

('Lobst0001', 'IMP00006', 15, 15, DATEADD(DAY, 14, CAST(GETDATE() AS DATE)), 110000);
