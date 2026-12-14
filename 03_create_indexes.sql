-- VTYS | CarRentalDB | Ortak tasarim v1.0
-- 03 - FK ve tarih araligi sorgulari icin ek indeksler
-- 02_create_tables.sql sonrasinda bir kez calistirin.
USE [CarRentalDB];
GO
SET XACT_ABORT ON;
GO
BEGIN TRY
    BEGIN TRANSACTION;

    -- Models.BrandID: UQ_Models_Brand_ModelName zaten kapsiyor.
    CREATE INDEX IX_Models_CategoryID ON dbo.Models (CategoryID);
    CREATE INDEX IX_Vehicles_ModelID ON dbo.Vehicles (ModelID);
    CREATE INDEX IX_Vehicles_BranchID ON dbo.Vehicles (BranchID);
    CREATE INDEX IX_Employees_BranchID ON dbo.Employees (BranchID);
    CREATE INDEX IX_Reservations_CustomerID ON dbo.Reservations (CustomerID);
    CREATE INDEX IX_Reservations_Vehicle_Status_Dates
        ON dbo.Reservations (VehicleID, Status, StartDate, EndDate);
    -- Rentals.ReservationID: UQ_Rentals_ReservationID zaten kapsiyor.
    CREATE INDEX IX_Rentals_EmployeeID ON dbo.Rentals (EmployeeID);
    CREATE INDEX IX_Payments_RentalID ON dbo.Payments (RentalID);
    CREATE INDEX IX_Maintenance_Vehicle_Status_Dates
        ON dbo.Maintenance (VehicleID, Status, StartDate, EndDate);

    COMMIT TRANSACTION;
    PRINT N'9 ek indeks olusturuldu.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- Beklenen: 9 ek indeks, 11 PK ve 11 FK.
SELECT
    DB_NAME() AS DatabaseName,
    (SELECT COUNT(*) FROM sys.indexes i JOIN sys.tables t ON t.object_id=i.object_id
     WHERE t.is_ms_shipped=0 AND i.name LIKE N'IX[_]%' AND i.is_disabled=0
       AND i.is_hypothetical=0) AS AdditionalIndexCount,
    (SELECT COUNT(*) FROM sys.key_constraints WHERE type='PK') AS PrimaryKeyCount,
    (SELECT COUNT(*) FROM sys.foreign_keys) AS ForeignKeyCount;
GO
SELECT t.name AS TableName, i.name AS IndexName,
       STRING_AGG(CONVERT(nvarchar(max), c.name), N', ')
         WITHIN GROUP (ORDER BY ic.key_ordinal) AS KeyColumns
FROM sys.indexes i
JOIN sys.tables t ON t.object_id = i.object_id
JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id
JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id
WHERE t.is_ms_shipped=0 AND i.name LIKE N'IX[_]%'
  AND i.is_disabled=0 AND i.is_hypothetical=0 AND ic.key_ordinal > 0
GROUP BY t.name, i.name
ORDER BY t.name, i.name;
GO
