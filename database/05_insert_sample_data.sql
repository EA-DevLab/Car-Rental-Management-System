-- VTYS | CarRentalDB | Ortak tasarim v1.0
-- 05 - Ornek veriler (tamami kurgusal). 02, 03 ve 04 sonrasinda bir kez calistirin.
-- Tarihler proje donemine gore sabit: Aralik 2026.
USE [CarRentalDB];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    -- Mevcut verileri silmeden, yalniz bos tablolara ornek veri yukle.
    IF EXISTS (SELECT 1 FROM dbo.Customers) OR EXISTS (SELECT 1 FROM dbo.Brands)
       OR EXISTS (SELECT 1 FROM dbo.Categories) OR EXISTS (SELECT 1 FROM dbo.Models)
       OR EXISTS (SELECT 1 FROM dbo.Branches) OR EXISTS (SELECT 1 FROM dbo.Vehicles)
       OR EXISTS (SELECT 1 FROM dbo.Employees) OR EXISTS (SELECT 1 FROM dbo.Reservations)
       OR EXISTS (SELECT 1 FROM dbo.Rentals) OR EXISTS (SELECT 1 FROM dbo.Payments)
       OR EXISTS (SELECT 1 FROM dbo.Maintenance)
        THROW 52000, N'Ornek veri betigi yalniz bos tablolarda calistirilabilir.', 1;

    INSERT INTO dbo.Customers (FirstName, LastName, Email, Phone, DriverLicenseNo, BirthDate)
    VALUES (N'Ahmet', N'Yılmaz', N'ahmet@example.com', N'05000000001', N'TEST-EHL-001', '19900512'),
           (N'Ayşe', N'Demir', N'ayse@example.com', N'05000000002', N'TEST-EHL-002', '19950320'),
           (N'Mehmet', N'Kaya', N'mehmet@example.com', N'05000000003', N'TEST-EHL-003', '19880815'),
           (N'Elif', N'Çelik', N'elif@example.com', N'05000000004', N'TEST-EHL-004', '19990910'),
           (N'Can', N'Aydın', N'can@example.com', N'05000000005', N'TEST-EHL-005', '19970625'),
           (N'Zeynep', N'Arslan', N'zeynep@example.com', N'05000000006', N'TEST-EHL-006', '19920218');

    INSERT INTO dbo.Brands (BrandName)
    VALUES (N'Volkswagen'), (N'Renault'), (N'Toyota'), (N'Fiat'), (N'BMW');

    INSERT INTO dbo.Categories (CategoryName, Description)
    VALUES (N'Ekonomik', N'Uygun fiyatlı şehir araçları'),
           (N'Sedan', N'Konforlu binek araçlar'),
           (N'SUV', N'Yüksek sürüş pozisyonlu araçlar'),
           (N'Lüks', N'Üst segment araçlar');

    INSERT INTO dbo.Models (BrandID, CategoryID, ModelName)
    SELECT b.BrandID, c.CategoryID, x.ModelName
    FROM (VALUES (N'Volkswagen', N'SUV', N'Taigo'),
                 (N'Renault', N'Ekonomik', N'Clio'),
                 (N'Toyota', N'Sedan', N'Corolla'),
                 (N'Fiat', N'Sedan', N'Egea'),
                 (N'BMW', N'Lüks', N'320i'),
                 (N'Volkswagen', N'Ekonomik', N'Polo')) x(BrandName, CategoryName, ModelName)
    JOIN dbo.Brands b ON b.BrandName=x.BrandName
    JOIN dbo.Categories c ON c.CategoryName=x.CategoryName;

    INSERT INTO dbo.Branches (BranchName, City, Address, Phone)
    VALUES (N'Ankara Merkez', N'Ankara', N'Çankaya - Örnek şube adresi', N'03120000001'),
           (N'İstanbul Merkez', N'İstanbul', N'Kadıköy - Örnek şube adresi', N'02160000002'),
           (N'İzmir Merkez', N'İzmir', N'Konak - Örnek şube adresi', N'02320000003');

    INSERT INTO dbo.Employees (BranchID, FirstName, LastName, Email, Position, HireDate)
    SELECT b.BranchID, x.FirstName, x.LastName, x.Email, x.Position, x.HireDate
    FROM (VALUES (N'Ankara Merkez', N'Deniz', N'Öztürk', N'deniz.staff@example.com', N'Kiralama danışmanı', '20220501'),
                 (N'Ankara Merkez', N'Merve', N'Koç', N'merve.staff@example.com', N'Şube yöneticisi', '20210315'),
                 (N'İstanbul Merkez', N'Burak', N'Şahin', N'burak.staff@example.com', N'Kiralama danışmanı', '20230612'),
                 (N'İzmir Merkez', N'Selin', N'Yıldız', N'selin.staff@example.com', N'Kiralama danışmanı', '20240110')) x(BranchName, FirstName, LastName, Email, Position, HireDate)
    JOIN dbo.Branches b ON b.BranchName=x.BranchName;

    INSERT INTO dbo.Vehicles (ModelID, BranchID, PlateNumber, ModelYear, Color, Mileage, DailyPrice, IsActive)
    SELECT m.ModelID, b.BranchID, x.PlateNumber, x.ModelYear, x.Color, x.Mileage, x.DailyPrice, x.IsActive
    FROM (VALUES (N'Volkswagen', N'Taigo', N'Ankara Merkez', N'06 TEST 101', 2025, N'Beyaz', 12000, 2000.00, 1),
                 (N'Renault', N'Clio', N'Ankara Merkez', N'06 TEST 102', 2024, N'Gri', 28000, 1200.00, 1),
                 (N'Toyota', N'Corolla', N'İstanbul Merkez', N'34 TEST 103', 2025, N'Siyah', 15000, 1700.00, 1),
                 (N'Fiat', N'Egea', N'İzmir Merkez', N'35 TEST 104', 2024, N'Beyaz', 31000, 1400.00, 1),
                 (N'BMW', N'320i', N'Ankara Merkez', N'06 TEST 105', 2025, N'Mavi', 8000, 3500.00, 1),
                 (N'Volkswagen', N'Polo', N'İstanbul Merkez', N'34 TEST 106', 2023, N'Kırmızı', 42000, 1300.00, 1),
                 (N'Renault', N'Clio', N'İzmir Merkez', N'35 TEST 107', 2022, N'Gri', 65000, 1100.00, 0),
                 (N'Toyota', N'Corolla', N'Ankara Merkez', N'06 TEST 108', 2025, N'Beyaz', 9000, 1800.00, 1)) x(BrandName, ModelName, BranchName, PlateNumber, ModelYear, Color, Mileage, DailyPrice, IsActive)
    JOIN dbo.Brands br ON br.BrandName=x.BrandName
    JOIN dbo.Models m ON m.BrandID=br.BrandID AND m.ModelName=x.ModelName
    JOIN dbo.Branches b ON b.BranchName=x.BranchName;

    -- Onayli, bekleyen, iptal edilmis ve bitis gununde baslayan rezervasyonlar.
    INSERT INTO dbo.Reservations (CustomerID, VehicleID, StartDate, EndDate, ReservationDate, AgreedDailyPrice, Status)
    SELECT c.CustomerID, v.VehicleID, x.StartDate, x.EndDate, x.ReservationDate, x.Price, x.Status
    FROM (VALUES (N'ahmet@example.com', N'06 TEST 101', '20261201', '20261204', '2026-11-25T10:00:00', 1900.00, N'Confirmed'),
                 (N'ayse@example.com', N'06 TEST 102', '20261205', '20261208', '2026-12-01T11:00:00', 1200.00, N'Confirmed'),
                 (N'mehmet@example.com', N'34 TEST 103', '20261209', '20261211', '2026-12-03T12:00:00', 1700.00, N'Confirmed'),
                 (N'elif@example.com', N'35 TEST 104', '20261212', '20261216', '2026-12-07T09:00:00', 1400.00, N'Confirmed'),
                 (N'can@example.com', N'06 TEST 101', '20261218', '20261221', '2026-12-10T14:00:00', 2000.00, N'Confirmed'),
                 (N'zeynep@example.com', N'06 TEST 101', '20261221', '20261223', '2026-12-11T15:00:00', 2000.00, N'Confirmed'),
                 (N'ayse@example.com', N'06 TEST 101', '20261219', '20261220', '2026-12-12T10:00:00', 2000.00, N'Pending'),
                 (N'mehmet@example.com', N'06 TEST 105', '20261220', '20261222', '2026-12-12T11:00:00', 3500.00, N'Pending'),
                 (N'can@example.com', N'34 TEST 106', '20261215', '20261217', '2026-12-09T16:00:00', 1300.00, N'Cancelled'),
                 (N'zeynep@example.com', N'06 TEST 108', '20261222', '20261225', '2026-12-13T10:00:00', 1800.00, N'Confirmed')) x(Email, PlateNumber, StartDate, EndDate, ReservationDate, Price, Status)
    JOIN dbo.Customers c ON c.Email=x.Email
    JOIN dbo.Vehicles v ON v.PlateNumber=x.PlateNumber;

    -- Ilk uc arac iade edilir, dorduncu arac halen kiradadir.
    -- Iade trigger'i arac kilometrelerini otomatik gunceller.
    INSERT INTO dbo.Rentals (ReservationID, EmployeeID, PickupDate, ReturnDate, PickupMileage, ReturnMileage)
    SELECT r.ReservationID, e.EmployeeID, r.StartDate, x.ReturnDate, x.PickupMileage, x.ReturnMileage
    FROM (VALUES (N'06 TEST 101', '20261201', N'deniz.staff@example.com', CAST('20261204' AS date), 12000, 12350),
                 (N'06 TEST 102', '20261205', N'merve.staff@example.com', CAST('20261208' AS date), 28000, 28480),
                 (N'34 TEST 103', '20261209', N'burak.staff@example.com', CAST('20261211' AS date), 15000, 15200),
                 (N'35 TEST 104', '20261212', N'selin.staff@example.com', CAST(NULL AS date), 31000, NULL)) x(PlateNumber, StartDate, EmployeeEmail, ReturnDate, PickupMileage, ReturnMileage)
    JOIN dbo.Vehicles v ON v.PlateNumber=x.PlateNumber
    JOIN dbo.Reservations r ON r.VehicleID=v.VehicleID AND r.StartDate=x.StartDate
    JOIN dbo.Employees e ON e.Email=x.EmployeeEmail;

    -- Bir kiralamada iki odeme; bir acik kiralamada kismi odeme ornegi.
    INSERT INTO dbo.Payments (RentalID, Amount, PaymentDate, PaymentMethod)
    SELECT l.RentalID, x.Amount, x.PaymentDate, x.PaymentMethod
    FROM (VALUES (N'06 TEST 101', '20261201', 3000.00, '2026-12-01T10:00:00', N'Card'),
                 (N'06 TEST 101', '20261201', 2700.00, '2026-12-04T10:00:00', N'Transfer'),
                 (N'06 TEST 102', '20261205', 3600.00, '2026-12-05T11:00:00', N'Cash'),
                 (N'34 TEST 103', '20261209', 3400.00, '2026-12-09T12:00:00', N'Card'),
                 (N'35 TEST 104', '20261212', 2800.00, '2026-12-12T10:00:00', N'Card')) x(PlateNumber, StartDate, Amount, PaymentDate, PaymentMethod)
    JOIN dbo.Vehicles v ON v.PlateNumber=x.PlateNumber
    JOIN dbo.Reservations r ON r.VehicleID=v.VehicleID AND r.StartDate=x.StartDate
    JOIN dbo.Rentals l ON l.ReservationID=r.ReservationID;

    INSERT INTO dbo.Maintenance (VehicleID, StartDate, EndDate, Description, Cost, Status)
    SELECT v.VehicleID, x.StartDate, x.EndDate, x.Description, x.Cost, x.Status
    FROM (VALUES (N'06 TEST 101', '20261120', '20261121', N'Periyodik bakım', 2500.00, N'Completed'),
                 (N'06 TEST 105', '20261214', '20261216', N'Fren sistemi bakımı', 4500.00, N'InProgress'),
                 (N'34 TEST 106', '20261215', '20261217', N'Lastik değişimi', 6000.00, N'Planned'),
                 (N'35 TEST 107', '20261213', '20261218', N'Motor kontrolü', 0.00, N'InProgress'),
                 (N'06 TEST 108', '20261218', '20261219', N'İptal edilen bakım', 0.00, N'Cancelled')) x(PlateNumber, StartDate, EndDate, Description, Cost, Status)
    JOIN dbo.Vehicles v ON v.PlateNumber=x.PlateNumber;

    IF (SELECT COUNT(*) FROM dbo.Customers) <> 6 OR (SELECT COUNT(*) FROM dbo.Brands) <> 5
       OR (SELECT COUNT(*) FROM dbo.Categories) <> 4 OR (SELECT COUNT(*) FROM dbo.Models) <> 6
       OR (SELECT COUNT(*) FROM dbo.Branches) <> 3 OR (SELECT COUNT(*) FROM dbo.Employees) <> 4
       OR (SELECT COUNT(*) FROM dbo.Vehicles) <> 8 OR (SELECT COUNT(*) FROM dbo.Reservations) <> 10
       OR (SELECT COUNT(*) FROM dbo.Rentals) <> 4 OR (SELECT COUNT(*) FROM dbo.Payments) <> 5
       OR (SELECT COUNT(*) FROM dbo.Maintenance) <> 5
       THROW 52001, N'Ornek veri sayilari beklenen degerlerle uyusmuyor.', 1;
    COMMIT TRANSACTION;
    PRINT N'60 ornek kayit basariyla eklendi.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- Dogrulama 1: 11 tablodaki gercek kayit sayilari.
SELECT TableName, RecordCount, SUM(RecordCount) OVER () AS TotalRecordCount
FROM (
    SELECT 'Customers' AS TableName, COUNT(*) AS RecordCount FROM dbo.Customers
    UNION ALL SELECT 'Brands', COUNT(*) FROM dbo.Brands
    UNION ALL SELECT 'Categories', COUNT(*) FROM dbo.Categories
    UNION ALL SELECT 'Models', COUNT(*) FROM dbo.Models
    UNION ALL SELECT 'Branches', COUNT(*) FROM dbo.Branches
    UNION ALL SELECT 'Employees', COUNT(*) FROM dbo.Employees
    UNION ALL SELECT 'Vehicles', COUNT(*) FROM dbo.Vehicles
    UNION ALL SELECT 'Reservations', COUNT(*) FROM dbo.Reservations
    UNION ALL SELECT 'Rentals', COUNT(*) FROM dbo.Rentals
    UNION ALL SELECT 'Payments', COUNT(*) FROM dbo.Payments
    UNION ALL SELECT 'Maintenance', COUNT(*) FROM dbo.Maintenance
) AS Counts ORDER BY TableName;
-- Dogrulama 2: iade trigger'inin kilometre sonucunu goster.
SELECT v.PlateNumber, l.PickupMileage, l.ReturnMileage, v.Mileage AS CurrentMileage,
       CASE WHEN l.ReturnDate IS NULL THEN N'Open' ELSE N'Returned' END AS RentalStatus
FROM dbo.Rentals l JOIN dbo.Reservations r ON r.ReservationID=l.ReservationID
JOIN dbo.Vehicles v ON v.VehicleID=r.VehicleID ORDER BY v.PlateNumber;
GO
