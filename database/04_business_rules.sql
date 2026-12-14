-- VTYS | CarRentalDB | Ortak tasarim v1.0
-- 04 - Tablolar arasi is kurallari. 02 ve 03 sonrasi calistirin.
-- Tarih araliklari [baslangic, bitis). Test verileri daha sonra eklenecek.
USE [CarRentalDB];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Takvim ve teslim/iade kontrollerini ayni transaction kilidiyle sirala.
-- AFTER trigger oldugu icin eszamanli DML'de deadlock olasiligi vardir;
-- SQL Server kurban islemi geri alir. Uygulamada 1205 icin yeniden deneme gerekir.
CREATE OR ALTER PROCEDURE dbo.usp_LockRentalRules
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Result int;
    EXEC @Result = sys.sp_getapplock
        @Resource = N'CarRentalDB.BusinessRules',
        @LockMode = 'Exclusive', @LockOwner = 'Transaction',
        @LockTimeout = 10000, @DbPrincipal = 'public';
    IF @Result < 0
        THROW 51000, N'Is kurallari kilidi alinamadi; islemi yeniden deneyin.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.TR_Customers_ValidateBirthDate
ON dbo.Customers
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted WHERE BirthDate > CONVERT(date, SYSDATETIME()))
        THROW 51001, N'Dogum tarihi gelecekte olamaz.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.TR_Employees_ValidateHireDate
ON dbo.Employees
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted WHERE HireDate > CONVERT(date, SYSDATETIME()))
        THROW 51002, N'Ise giris tarihi gelecekte olamaz.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.TR_Reservations_BusinessRules
ON dbo.Reservations
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;
    EXEC dbo.usp_LockRentalRules;

    -- Kiralama olustuktan sonra rezervasyonun temel bilgileri korunur.
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.ReservationID = i.ReservationID
        JOIN dbo.Rentals r WITH (UPDLOCK, HOLDLOCK) ON r.ReservationID = i.ReservationID
        WHERE i.Status <> N'Confirmed' OR i.VehicleID <> d.VehicleID
           OR i.CustomerID <> d.CustomerID OR i.StartDate <> d.StartDate
           OR i.EndDate <> d.EndDate OR i.AgreedDailyPrice <> d.AgreedDailyPrice
    ) THROW 51010, N'Kiralamaya donusen rezervasyonun temel bilgileri degistirilemez.', 1;

    -- Aktif arac kosulu yeni onay veya takvim degisikliginde kontrol edilir.
    IF EXISTS (
        SELECT 1 FROM inserted i
        LEFT JOIN deleted d ON d.ReservationID = i.ReservationID
        JOIN dbo.Vehicles v WITH (UPDLOCK, HOLDLOCK) ON v.VehicleID = i.VehicleID
        WHERE i.Status = N'Confirmed' AND v.IsActive = 0
          AND (d.ReservationID IS NULL OR d.Status <> N'Confirmed'
               OR i.VehicleID <> d.VehicleID OR i.StartDate <> d.StartDate OR i.EndDate <> d.EndDate)
    ) THROW 51011, N'Pasif arac icin rezervasyon onaylanamaz.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK)
          ON r.VehicleID = i.VehicleID AND r.ReservationID <> i.ReservationID
        WHERE i.Status = N'Confirmed' AND r.Status = N'Confirmed'
          AND i.StartDate < r.EndDate AND r.StartDate < i.EndDate
    ) THROW 51012, N'Onayli rezervasyon tarihleri cakismaktadir.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.Maintenance m WITH (UPDLOCK, HOLDLOCK) ON m.VehicleID = i.VehicleID
        WHERE i.Status = N'Confirmed' AND m.Status IN (N'Planned', N'InProgress')
          AND i.StartDate < m.EndDate AND m.StartDate < i.EndDate
    ) THROW 51013, N'Rezervasyon aktif bakim donemiyle cakismaktadir.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.TR_Maintenance_BusinessRules
ON dbo.Maintenance
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;
    EXEC dbo.usp_LockRentalRules;

    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.VehicleID = i.VehicleID
        WHERE i.Status IN (N'Planned', N'InProgress') AND r.Status = N'Confirmed'
          AND i.StartDate < r.EndDate AND r.StartDate < i.EndDate
    ) THROW 51020, N'Bakim onayli rezervasyon donemiyle cakismaktadir.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.Maintenance m WITH (UPDLOCK, HOLDLOCK)
          ON m.VehicleID = i.VehicleID AND m.MaintenanceID <> i.MaintenanceID
        WHERE i.Status IN (N'Planned', N'InProgress') AND m.Status IN (N'Planned', N'InProgress')
          AND i.StartDate < m.EndDate AND m.StartDate < i.EndDate
    ) THROW 51021, N'Ayni aracin aktif bakim donemleri cakismaktadir.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.VehicleID = i.VehicleID
        JOIN dbo.Rentals l WITH (UPDLOCK, HOLDLOCK) ON l.ReservationID = r.ReservationID
        WHERE i.Status = N'InProgress' AND l.ReturnDate IS NULL
    ) THROW 51022, N'Iade edilmemis arac bakima alinamaz.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.TR_Rentals_BusinessRules
ON dbo.Rentals
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;
    EXEC dbo.usp_LockRentalRules;

    -- Teslim kaydi olustuktan sonra teslim bilgileri sabittir.
    -- Tamamlanmis iade geri acilmaz/degistirilmez; km gecmisi korunur.
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.RentalID = i.RentalID
        WHERE i.ReservationID <> d.ReservationID OR i.EmployeeID <> d.EmployeeID
           OR i.PickupDate <> d.PickupDate OR i.PickupMileage <> d.PickupMileage
           OR (d.ReturnDate IS NOT NULL AND
               (i.ReturnDate IS NULL OR i.ReturnDate <> d.ReturnDate OR i.ReturnMileage <> d.ReturnMileage))
    ) THROW 51030, N'Teslim bilgileri veya tamamlanmis iade degistirilemez.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.RentalID = i.RentalID
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.ReservationID = i.ReservationID
        JOIN dbo.Vehicles v WITH (UPDLOCK, HOLDLOCK) ON v.VehicleID = r.VehicleID
        JOIN dbo.Employees e WITH (UPDLOCK, HOLDLOCK) ON e.EmployeeID = i.EmployeeID
        WHERE d.RentalID IS NULL AND
          (r.Status <> N'Confirmed' OR v.IsActive = 0 OR i.PickupDate <> r.StartDate
           OR e.BranchID <> v.BranchID OR i.PickupMileage <> v.Mileage)
    ) THROW 51031, N'Teslim icin onayli rezervasyon, aktif arac, dogru tarih, sube ve kilometre gerekir.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.RentalID = i.RentalID
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.ReservationID = i.ReservationID
        JOIN dbo.Reservations otherR WITH (UPDLOCK, HOLDLOCK) ON otherR.VehicleID = r.VehicleID
        JOIN dbo.Rentals l WITH (UPDLOCK, HOLDLOCK) ON l.ReservationID = otherR.ReservationID
        WHERE d.RentalID IS NULL AND l.RentalID <> i.RentalID AND l.ReturnDate IS NULL
    ) THROW 51032, N'Aracin iade edilmemis baska kiralamasi bulunuyor.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.RentalID = i.RentalID
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.ReservationID = i.ReservationID
        JOIN dbo.Maintenance m WITH (UPDLOCK, HOLDLOCK) ON m.VehicleID = r.VehicleID
        WHERE d.RentalID IS NULL AND
            (m.Status = N'InProgress' OR (m.Status = N'Planned'
                AND m.StartDate <= i.PickupDate AND i.PickupDate < m.EndDate))
    ) THROW 51033, N'Bakimda olan arac teslim edilemez.', 1;

    -- Yalniz yeni tamamlanan iadeler; ayni aracin km degeri geriye gitmez.
    IF EXISTS (
        SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.RentalID = i.RentalID
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.ReservationID = i.ReservationID
        JOIN dbo.Vehicles v WITH (UPDLOCK, HOLDLOCK) ON v.VehicleID = r.VehicleID
        WHERE i.ReturnDate IS NOT NULL AND d.ReturnDate IS NULL AND i.ReturnMileage < v.Mileage
    ) THROW 51034, N'Iade kilometresi aracin guncel kilometresinden kucuk olamaz.', 1;

    ;WITH NewReturns AS (
        SELECT r.VehicleID, MAX(i.ReturnMileage) AS NewMileage
        FROM inserted i LEFT JOIN deleted d ON d.RentalID = i.RentalID
        JOIN dbo.Reservations r WITH (UPDLOCK, HOLDLOCK) ON r.ReservationID = i.ReservationID
        WHERE i.ReturnDate IS NOT NULL AND d.ReturnDate IS NULL
        GROUP BY r.VehicleID
    )
    UPDATE v SET Mileage = nr.NewMileage
    FROM dbo.Vehicles v JOIN NewReturns nr ON nr.VehicleID = v.VehicleID;
END;
GO
-- Yapisal dogrulama: 5 etkin trigger, 1 yardimci procedure.
SELECT DB_NAME() AS DatabaseName,
       (SELECT COUNT(*) FROM sys.triggers WHERE parent_class = 1 AND is_disabled = 0
        AND name IN (N'TR_Customers_ValidateBirthDate', N'TR_Employees_ValidateHireDate',
        N'TR_Reservations_BusinessRules', N'TR_Maintenance_BusinessRules', N'TR_Rentals_BusinessRules')) AS ActiveTriggerCount,
       (SELECT COUNT(*) FROM sys.procedures WHERE object_id = OBJECT_ID(N'dbo.usp_LockRentalRules')) AS HelperProcedureCount;
SELECT OBJECT_NAME(parent_id) AS TableName, name AS TriggerName, is_disabled AS IsDisabled
FROM sys.triggers WHERE parent_class = 1 AND is_ms_shipped = 0 ORDER BY TableName;
GO
