-- VTYS | CarRentalDB | Ortak tasarim v1.0
-- 02 - 11 tablo, 64 sutun, 11 yabanci anahtar
-- Bos CarRentalDB veritabaninda bir kez calistirin.
USE [CarRentalDB];
GO
SET XACT_ABORT ON;
GO
BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.Customers (
        CustomerID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customers PRIMARY KEY,
        FirstName NVARCHAR(50) NOT NULL,
        LastName NVARCHAR(50) NOT NULL,
        Email NVARCHAR(100) NOT NULL CONSTRAINT UQ_Customers_Email UNIQUE,
        Phone NVARCHAR(20) NOT NULL,
        DriverLicenseNo NVARCHAR(30) NOT NULL CONSTRAINT UQ_Customers_DriverLicenseNo UNIQUE,
        BirthDate DATE NOT NULL
    );

    CREATE TABLE dbo.Brands (
        BrandID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Brands PRIMARY KEY,
        BrandName NVARCHAR(50) NOT NULL CONSTRAINT UQ_Brands_BrandName UNIQUE
    );

    CREATE TABLE dbo.Categories (
        CategoryID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
        CategoryName NVARCHAR(50) NOT NULL CONSTRAINT UQ_Categories_CategoryName UNIQUE,
        Description NVARCHAR(250) NULL
    );

    CREATE TABLE dbo.Models (
        ModelID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Models PRIMARY KEY,
        BrandID INT NOT NULL,
        CategoryID INT NOT NULL,
        ModelName NVARCHAR(50) NOT NULL,
        CONSTRAINT FK_Models_Brands FOREIGN KEY (BrandID) REFERENCES dbo.Brands(BrandID),
        CONSTRAINT FK_Models_Categories FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID),
        CONSTRAINT UQ_Models_Brand_ModelName UNIQUE (BrandID, ModelName)
    );

    CREATE TABLE dbo.Branches (
        BranchID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Branches PRIMARY KEY,
        BranchName NVARCHAR(100) NOT NULL,
        City NVARCHAR(50) NOT NULL,
        Address NVARCHAR(250) NOT NULL,
        Phone NVARCHAR(20) NOT NULL
    );

    CREATE TABLE dbo.Vehicles (
        VehicleID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Vehicles PRIMARY KEY,
        ModelID INT NOT NULL,
        BranchID INT NOT NULL,
        PlateNumber NVARCHAR(15) NOT NULL CONSTRAINT UQ_Vehicles_PlateNumber UNIQUE,
        ModelYear SMALLINT NOT NULL,
        Color NVARCHAR(30) NOT NULL,
        Mileage INT NOT NULL,
        DailyPrice DECIMAL(10,2) NOT NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_Vehicles_IsActive DEFAULT (1),
        CONSTRAINT FK_Vehicles_Models FOREIGN KEY (ModelID) REFERENCES dbo.Models(ModelID),
        CONSTRAINT FK_Vehicles_Branches FOREIGN KEY (BranchID) REFERENCES dbo.Branches(BranchID),
        CONSTRAINT CK_Vehicles_ModelYear CHECK (ModelYear BETWEEN 1900 AND 2100),
        CONSTRAINT CK_Vehicles_Mileage CHECK (Mileage >= 0),
        CONSTRAINT CK_Vehicles_DailyPrice CHECK (DailyPrice > 0)
    );

    CREATE TABLE dbo.Employees (
        EmployeeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Employees PRIMARY KEY,
        BranchID INT NOT NULL,
        FirstName NVARCHAR(50) NOT NULL,
        LastName NVARCHAR(50) NOT NULL,
        Email NVARCHAR(100) NOT NULL CONSTRAINT UQ_Employees_Email UNIQUE,
        Position NVARCHAR(50) NOT NULL,
        HireDate DATE NOT NULL,
        CONSTRAINT FK_Employees_Branches FOREIGN KEY (BranchID) REFERENCES dbo.Branches(BranchID)
    );

    CREATE TABLE dbo.Reservations (
        ReservationID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reservations PRIMARY KEY,
        CustomerID INT NOT NULL,
        VehicleID INT NOT NULL,
        StartDate DATE NOT NULL,
        EndDate DATE NOT NULL,
        ReservationDate DATETIME2(0) NOT NULL CONSTRAINT DF_Reservations_ReservationDate DEFAULT (SYSDATETIME()),
        AgreedDailyPrice DECIMAL(10,2) NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Reservations_Status DEFAULT (N'Pending'),
        CONSTRAINT FK_Reservations_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
        CONSTRAINT FK_Reservations_Vehicles FOREIGN KEY (VehicleID) REFERENCES dbo.Vehicles(VehicleID),
        CONSTRAINT CK_Reservations_Dates CHECK (EndDate > StartDate),
        CONSTRAINT CK_Reservations_Price CHECK (AgreedDailyPrice > 0),
        CONSTRAINT CK_Reservations_Status CHECK (Status IN (N'Pending', N'Confirmed', N'Cancelled'))
    );

    CREATE TABLE dbo.Rentals (
        RentalID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Rentals PRIMARY KEY,
        ReservationID INT NOT NULL CONSTRAINT UQ_Rentals_ReservationID UNIQUE,
        EmployeeID INT NOT NULL,
        PickupDate DATE NOT NULL,
        ReturnDate DATE NULL,
        PickupMileage INT NOT NULL,
        ReturnMileage INT NULL,
        CONSTRAINT FK_Rentals_Reservations FOREIGN KEY (ReservationID) REFERENCES dbo.Reservations(ReservationID),
        CONSTRAINT FK_Rentals_Employees FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),
        CONSTRAINT CK_Rentals_PickupMileage CHECK (PickupMileage >= 0),
        CONSTRAINT CK_Rentals_ReturnPair CHECK (
            (ReturnDate IS NULL AND ReturnMileage IS NULL)
            OR (ReturnDate IS NOT NULL AND ReturnMileage IS NOT NULL)
        ),
        CONSTRAINT CK_Rentals_ReturnDate CHECK (ReturnDate IS NULL OR ReturnDate >= PickupDate),
        CONSTRAINT CK_Rentals_ReturnMileage CHECK (ReturnMileage IS NULL OR ReturnMileage >= PickupMileage)
    );

    CREATE TABLE dbo.Payments (
        PaymentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Payments PRIMARY KEY,
        RentalID INT NOT NULL,
        Amount DECIMAL(10,2) NOT NULL,
        PaymentDate DATETIME2(0) NOT NULL CONSTRAINT DF_Payments_PaymentDate DEFAULT (SYSDATETIME()),
        PaymentMethod NVARCHAR(20) NOT NULL,
        CONSTRAINT FK_Payments_Rentals FOREIGN KEY (RentalID) REFERENCES dbo.Rentals(RentalID),
        CONSTRAINT CK_Payments_Amount CHECK (Amount > 0),
        CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN (N'Cash', N'Card', N'Transfer'))
    );

    CREATE TABLE dbo.Maintenance (
        MaintenanceID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Maintenance PRIMARY KEY,
        VehicleID INT NOT NULL,
        StartDate DATE NOT NULL,
        EndDate DATE NOT NULL,
        Description NVARCHAR(250) NOT NULL,
        Cost DECIMAL(10,2) NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Maintenance_Status DEFAULT (N'Planned'),
        CONSTRAINT FK_Maintenance_Vehicles FOREIGN KEY (VehicleID) REFERENCES dbo.Vehicles(VehicleID),
        CONSTRAINT CK_Maintenance_Dates CHECK (EndDate > StartDate),
        CONSTRAINT CK_Maintenance_Cost CHECK (Cost >= 0),
        CONSTRAINT CK_Maintenance_Status CHECK (Status IN (N'Planned', N'InProgress', N'Completed', N'Cancelled'))
    );

    COMMIT TRANSACTION;
    PRINT N'11 tablo olusturma islemi tamamlandi.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- Yapisal dogrulama: beklenen degerler 11 / 64 / 11 / 11.
SELECT
    DB_NAME() AS DatabaseName,
    (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS TableCount,
    (SELECT COUNT(*) FROM sys.columns c JOIN sys.tables t ON c.object_id = t.object_id WHERE t.is_ms_shipped = 0) AS ColumnCount,
    (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'PK') AS PrimaryKeyCount,
    (SELECT COUNT(*) FROM sys.foreign_keys) AS ForeignKeyCount;
GO
SELECT SCHEMA_NAME(schema_id) AS SchemaName, name AS TableName
FROM sys.tables
WHERE is_ms_shipped = 0
ORDER BY name;
GO
-- Dogum/ise giris tarihi, tablolar arasi kurallar ve ek indeksler
-- sonraki betiklerde uygulanacaktir. Bu betik ornek veri eklemez.
