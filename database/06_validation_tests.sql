-- VTYS | CarRentalDB | 06 - Dogrulama testleri
-- 02-05 betiklerinden sonra, yeni sorgu penceresinde tumunu calistirin.
-- Her test ayri transaction; test verileri geri alinir. IDENTITY sayacinda bosluklar kalabilir.
-- Testler tek oturum icindir; eszamanli islem testi yapmaz.
USE [CarRentalDB];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT <> 0 THROW 52990,N'Once acik transactioni kapatin.',1;
DROP TABLE IF EXISTS #QAResults;
CREATE TABLE #QAResults(TestNo int PRIMARY KEY, TestName nvarchar(150), ExpectedError int, ActualError int, Result varchar(4), Detail nvarchar(2048));
DECLARE @c int=(SELECT CustomerID FROM dbo.Customers WHERE Email=N'ahmet@example.com'),
 @v101 int=(SELECT VehicleID FROM dbo.Vehicles WHERE PlateNumber=N'06 TEST 101'),
 @v104 int=(SELECT VehicleID FROM dbo.Vehicles WHERE PlateNumber=N'35 TEST 104'),
 @v105 int=(SELECT VehicleID FROM dbo.Vehicles WHERE PlateNumber=N'06 TEST 105'),
 @v107 int=(SELECT VehicleID FROM dbo.Vehicles WHERE PlateNumber=N'35 TEST 107'),
 @eAnkara int=(SELECT EmployeeID FROM dbo.Employees WHERE Email=N'deniz.staff@example.com'),
 @eIzmir int=(SELECT EmployeeID FROM dbo.Employees WHERE Email=N'selin.staff@example.com'),
 @r101 int,@rFuture101 int,@rPending105 int,@l101 int,@l104 int,@newR int;
SELECT @r101=ReservationID FROM dbo.Reservations WHERE VehicleID=@v101 AND StartDate='20261201';
SELECT @rFuture101=ReservationID FROM dbo.Reservations WHERE VehicleID=@v101 AND StartDate='20261218';
SELECT @rPending105=ReservationID FROM dbo.Reservations WHERE VehicleID=@v105 AND StartDate='20261220';
SELECT @l101=RentalID FROM dbo.Rentals WHERE ReservationID=@r101;
SELECT @l104=l.RentalID FROM dbo.Rentals l JOIN dbo.Reservations r ON r.ReservationID=l.ReservationID WHERE r.VehicleID=@v104 AND l.ReturnDate IS NULL;
IF @c IS NULL OR @v101 IS NULL OR @v104 IS NULL OR @v105 IS NULL OR @v107 IS NULL OR @eAnkara IS NULL OR @eIzmir IS NULL OR @r101 IS NULL OR @rFuture101 IS NULL OR @rPending105 IS NULL OR @l101 IS NULL OR @l104 IS NULL
 THROW 52991,N'05 ornek veri seti eksik veya degismis.',1;

-- 1. Tekrar eden plaka
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Vehicles(ModelID,BranchID,PlateNumber,ModelYear,Color,Mileage,DailyPrice) SELECT ModelID,BranchID,PlateNumber,ModelYear,Color,Mileage,DailyPrice FROM dbo.Vehicles WHERE VehicleID=@v101;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(1,N'Tekrar eden plaka',2627,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(1,N'Tekrar eden plaka',2627,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=2627 AND CHARINDEX(N'UQ_Vehicles_PlateNumber',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 2. Tekrar eden e-posta
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Customers(FirstName,LastName,Email,Phone,DriverLicenseNo,BirthDate) VALUES(N'Test',N'Test',N'ahmet@example.com',N'0',N'TEST-QA-001','19900101');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(2,N'Tekrar eden e-posta',2627,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(2,N'Tekrar eden e-posta',2627,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=2627 AND CHARINDEX(N'UQ_Customers_Email',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 3. Tekrar eden ehliyet
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Customers(FirstName,LastName,Email,Phone,DriverLicenseNo,BirthDate) VALUES(N'Test',N'Test',N'qa@example.com',N'0',N'TEST-EHL-001','19900101');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(3,N'Tekrar eden ehliyet',2627,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(3,N'Tekrar eden ehliyet',2627,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=2627 AND CHARINDEX(N'UQ_Customers_DriverLicenseNo',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 4. Zorunlu alan NULL
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Customers SET FirstName=NULL WHERE CustomerID=@c;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(4,N'Zorunlu alan NULL',515,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(4,N'Zorunlu alan NULL',515,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=515 AND CHARINDEX(N'FirstName',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 5. Gecersiz musteri FK
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(-1,@v101,'20270101','20270103',2000,N'Pending');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(5,N'Gecersiz musteri FK',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(5,N'Gecersiz musteri FK',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'FK_Reservations_Customers',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 6. Gecersiz arac FK
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,-1,'20270101','20270103',2000,N'Pending');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(6,N'Gecersiz arac FK',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(6,N'Gecersiz arac FK',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'FK_Reservations_Vehicles',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 7. Negatif gunluk fiyat
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Vehicles SET DailyPrice=-1 WHERE VehicleID=@v101;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(7,N'Negatif gunluk fiyat',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(7,N'Negatif gunluk fiyat',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Vehicles_DailyPrice',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 8. Negatif kilometre
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Vehicles SET Mileage=-1 WHERE VehicleID=@v101;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(8,N'Negatif kilometre',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(8,N'Negatif kilometre',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Vehicles_Mileage',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 9. Gecersiz rezervasyon tarihleri
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20270103','20270101',2000,N'Confirmed');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(9,N'Gecersiz rezervasyon tarihleri',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(9,N'Gecersiz rezervasyon tarihleri',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Reservations_Dates',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 10. Gecersiz rezervasyon durumu
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20270101','20270103',2000,N'Invalid');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(10,N'Gecersiz rezervasyon durumu',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(10,N'Gecersiz rezervasyon durumu',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Reservations_Status',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 11. Negatif anlasilan fiyat
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20270101','20270103',-1,N'Pending');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(11,N'Negatif anlasilan fiyat',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(11,N'Negatif anlasilan fiyat',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Reservations_Price',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 12. Negatif odeme
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Payments(RentalID,Amount,PaymentMethod) VALUES(@l101,-1,N'Card');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(12,N'Negatif odeme',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(12,N'Negatif odeme',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Payments_Amount',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 13. Gecersiz odeme yontemi
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Payments(RentalID,Amount,PaymentMethod) VALUES(@l101,10,N'Invalid');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(13,N'Gecersiz odeme yontemi',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(13,N'Gecersiz odeme yontemi',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Payments_Method',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 14. Negatif bakim maliyeti
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Maintenance SET Cost=-1 WHERE VehicleID=@v105;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(14,N'Negatif bakim maliyeti',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(14,N'Negatif bakim maliyeti',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Maintenance_Cost',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 15. Gecersiz bakim tarihleri
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Maintenance(VehicleID,StartDate,EndDate,Description,Cost,Status) VALUES(@v105,'20270103','20270101',N'Test',0,N'Planned');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(15,N'Gecersiz bakim tarihleri',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(15,N'Gecersiz bakim tarihleri',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Maintenance_Dates',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 16. Gelecekte dogum tarihi
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Customers SET BirthDate=DATEADD(day,1,CONVERT(date,SYSDATETIME())) WHERE CustomerID=@c;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(16,N'Gelecekte dogum tarihi',51001,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(16,N'Gelecekte dogum tarihi',51001,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51001 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 17. Gelecekte ise giris
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Employees SET HireDate=DATEADD(day,1,CONVERT(date,SYSDATETIME())) WHERE EmployeeID=@eAnkara;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(17,N'Gelecekte ise giris',51002,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(17,N'Gelecekte ise giris',51002,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51002 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 18. Onayli rezervasyon cakismasi
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20261219','20261220',2000,N'Confirmed');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(18,N'Onayli rezervasyon cakismasi',51012,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(18,N'Onayli rezervasyon cakismasi',51012,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51012 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 19. Bekleyen rezervasyonu cakismali onaylama
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Reservations SET Status=N'Confirmed' WHERE VehicleID=@v101 AND Status=N'Pending';
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(19,N'Bekleyen rezervasyonu cakismali onaylama',51012,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(19,N'Bekleyen rezervasyonu cakismali onaylama',51012,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51012 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 20. Pasif arac onayi
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v107,'20270101','20270103',2000,N'Confirmed');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(20,N'Pasif arac onayi',51011,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(20,N'Pasif arac onayi',51011,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51011 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 21. Bakimla cakisan rezervasyon
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v105,'20261214','20261215',2000,N'Confirmed');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(21,N'Bakimla cakisan rezervasyon',51013,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(21,N'Bakimla cakisan rezervasyon',51013,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51013 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 22. Rezervasyonla cakisan bakim
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Maintenance(VehicleID,StartDate,EndDate,Description,Cost,Status) VALUES(@v101,'20261219','20261220',N'Test',0,N'Planned');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(22,N'Rezervasyonla cakisan bakim',51020,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(22,N'Rezervasyonla cakisan bakim',51020,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51020 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 23. Bakimla cakisan bakim
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Maintenance(VehicleID,StartDate,EndDate,Description,Cost,Status) VALUES(@v105,'20261215','20261217',N'Test',0,N'Planned');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(23,N'Bakimla cakisan bakim',51021,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(23,N'Bakimla cakisan bakim',51021,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51021 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 24. Acik kiralamadaki araci bakima alma
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Maintenance(VehicleID,StartDate,EndDate,Description,Cost,Status) VALUES(@v104,'20270101','20270103',N'Test',0,N'InProgress');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(24,N'Acik kiralamadaki araci bakima alma',51022,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(24,N'Acik kiralamadaki araci bakima alma',51022,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51022 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 25. Kiralamaya donusen rezervasyonu iptal
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Reservations SET Status=N'Cancelled' WHERE ReservationID=@r101;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(25,N'Kiralamaya donusen rezervasyonu iptal',51010,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(25,N'Kiralamaya donusen rezervasyonu iptal',51010,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51010 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 26. Bir rezervasyona ikinci kiralama
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Rentals(ReservationID,EmployeeID,PickupDate,PickupMileage) VALUES(@r101,@eAnkara,'20261201',12350);
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(26,N'Bir rezervasyona ikinci kiralama',2627,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(26,N'Bir rezervasyona ikinci kiralama',2627,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=2627 AND CHARINDEX(N'UQ_Rentals_ReservationID',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 27. Yanlis subeden teslim
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Rentals(ReservationID,EmployeeID,PickupDate,PickupMileage) VALUES(@rFuture101,@eIzmir,'20261218',12350);
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(27,N'Yanlis subeden teslim',51031,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(27,N'Yanlis subeden teslim',51031,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51031 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 28. Onaysiz rezervasyondan teslim
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Rentals(ReservationID,EmployeeID,PickupDate,PickupMileage) VALUES(@rPending105,@eAnkara,'20261220',8000);
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(28,N'Onaysiz rezervasyondan teslim',51031,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(28,N'Onaysiz rezervasyondan teslim',51031,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51031 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 29. Iade edilmemis araci tekrar teslim
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v104,'20261216','20261218',2000,N'Confirmed');
SET @newR=CONVERT(int,SCOPE_IDENTITY());
INSERT dbo.Rentals(ReservationID,EmployeeID,PickupDate,PickupMileage) VALUES(@newR,@eIzmir,'20261216',31000);
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(29,N'Iade edilmemis araci tekrar teslim',51032,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(29,N'Iade edilmemis araci tekrar teslim',51032,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51032 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 30. Bakimda olan araci teslim
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Reservations SET Status=N'Confirmed' WHERE ReservationID=@rPending105;
INSERT dbo.Rentals(ReservationID,EmployeeID,PickupDate,PickupMileage) VALUES(@rPending105,@eAnkara,'20261220',8000);
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(30,N'Bakimda olan araci teslim',51033,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(30,N'Bakimda olan araci teslim',51033,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51033 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 31. Tamamlanmis iadeyi degistirme
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Rentals SET ReturnMileage=ReturnMileage+1 WHERE RentalID=@l101;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(31,N'Tamamlanmis iadeyi degistirme',51030,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(31,N'Tamamlanmis iadeyi degistirme',51030,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51030 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 32. Iade bilgileri eksik
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Rentals SET ReturnDate='20261214' WHERE RentalID=@l104;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(32,N'Iade bilgileri eksik',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(32,N'Iade bilgileri eksik',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Rentals_ReturnPair',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 33. Iade kilometresi teslimden dusuk
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Rentals SET ReturnDate='20261214',ReturnMileage=30999 WHERE RentalID=@l104;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(33,N'Iade kilometresi teslimden dusuk',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(33,N'Iade kilometresi teslimden dusuk',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Rentals_ReturnMileage',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 34. Iade tarihi teslimden once
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Rentals SET ReturnDate='20261211',ReturnMileage=31100 WHERE RentalID=@l104;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(34,N'Iade tarihi teslimden once',547,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(34,N'Iade tarihi teslimden once',547,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=547 AND CHARINDEX(N'CK_Rentals_ReturnDate',ERROR_MESSAGE())>0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 35. Iade km guncel km altinda
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Vehicles SET Mileage=31200 WHERE VehicleID=@v104;
UPDATE dbo.Rentals SET ReturnDate='20261214',ReturnMileage=31100 WHERE RentalID=@l104;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(35,N'Iade km guncel km altinda',51034,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(35,N'Iade km guncel km altinda',51034,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51034 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 36. Tek komutta iki cakisan onay
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20270101','20270104',2000,N'Confirmed'),(@c,@v101,'20270103','20270105',2000,N'Confirmed');
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(36,N'Tek komutta iki cakisan onay',51012,0,'FAIL',N'Beklenen hata olusmadi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(36,N'Tek komutta iki cakisan onay',51012,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=51012 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 37. Bitis gununde yeni rezervasyon
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20261223','20261224',2000,N'Confirmed');
IF NOT EXISTS(SELECT 1 FROM dbo.Reservations WHERE VehicleID=@v101 AND StartDate='20261223' AND Status=N'Confirmed') THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(37,N'Bitis gununde yeni rezervasyon',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(37,N'Bitis gununde yeni rezervasyon',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 38. Cakisan bekleyen rezervasyon
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20261219','20261220',2000,N'Pending');
IF SCOPE_IDENTITY() IS NULL THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(38,N'Cakisan bekleyen rezervasyon',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(38,N'Cakisan bekleyen rezervasyon',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 39. Cakisan iptal rezervasyonu
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20261219','20261220',2000,N'Cancelled');
IF SCOPE_IDENTITY() IS NULL THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(39,N'Cakisan iptal rezervasyonu',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(39,N'Cakisan iptal rezervasyonu',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 40. Gecerli rezervasyon ve teslim
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice,Status) VALUES(@c,@v101,'20270101','20270103',2000,N'Confirmed');
SET @newR=CONVERT(int,SCOPE_IDENTITY());
INSERT dbo.Rentals(ReservationID,EmployeeID,PickupDate,PickupMileage) VALUES(@newR,@eAnkara,'20270101',12350);
IF NOT EXISTS(SELECT 1 FROM dbo.Rentals WHERE ReservationID=@newR AND ReturnDate IS NULL) THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(40,N'Gecerli rezervasyon ve teslim',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(40,N'Gecerli rezervasyon ve teslim',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 41. Gecerli iade ve otomatik kilometre
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Rentals SET ReturnDate='20261214',ReturnMileage=31300 WHERE RentalID=@l104;
IF NOT EXISTS(SELECT 1 FROM dbo.Vehicles WHERE VehicleID=@v104 AND Mileage=31300) OR NOT EXISTS(SELECT 1 FROM dbo.Rentals WHERE RentalID=@l104 AND ReturnDate='20261214' AND ReturnMileage=31300) THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(41,N'Gecerli iade ve otomatik kilometre',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(41,N'Gecerli iade ve otomatik kilometre',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 42. Bir kiralamaya ek odeme
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @beforePay int=(SELECT COUNT(*) FROM dbo.Payments WHERE RentalID=@l104);
INSERT dbo.Payments(RentalID,Amount,PaymentMethod) VALUES(@l104,100,N'Card');
IF (SELECT COUNT(*) FROM dbo.Payments WHERE RentalID=@l104)<>@beforePay+1 THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(42,N'Bir kiralamaya ek odeme',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(42,N'Bir kiralamaya ek odeme',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 43. Rezervasyon fiyati korunuyor
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Vehicles SET DailyPrice=2500 WHERE VehicleID=@v101;
IF NOT EXISTS(SELECT 1 FROM dbo.Reservations WHERE ReservationID=@r101 AND AgreedDailyPrice=1900) THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(43,N'Rezervasyon fiyati korunuyor',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(43,N'Rezervasyon fiyati korunuyor',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 44. Gecerli bakim kaydi
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Maintenance(VehicleID,StartDate,EndDate,Description,Cost,Status) VALUES(@v105,'20270101','20270103',N'Test',0,N'Planned');
IF SCOPE_IDENTITY() IS NULL THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(44,N'Gecerli bakim kaydi',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(44,N'Gecerli bakim kaydi',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

-- 45. Varsayilan rezervasyon durumu
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Reservations(CustomerID,VehicleID,StartDate,EndDate,AgreedDailyPrice) VALUES(@c,@v101,'20270101','20270103',2000);
SET @newR=CONVERT(int,SCOPE_IDENTITY());
IF NOT EXISTS(SELECT 1 FROM dbo.Reservations WHERE ReservationID=@newR AND Status=N'Pending' AND ReservationDate IS NOT NULL) THROW 52999,N'Dogrulama basarisiz',1;
    ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(45,N'Varsayilan rezervasyon durumu',0,0,'PASS',N'Gecerli islem dogrulandi.');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT #QAResults VALUES(45,N'Varsayilan rezervasyon durumu',0,ERROR_NUMBER(),CASE WHEN ERROR_NUMBER()=0 THEN 'PASS' ELSE 'FAIL' END,ERROR_MESSAGE());
END CATCH;

SELECT TestNo,TestName,ExpectedError,ActualError,Result,Detail FROM #QAResults ORDER BY TestNo;
SELECT COUNT(*) AS TotalTests, SUM(CASE WHEN Result='PASS' THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Result='FAIL' THEN 1 ELSE 0 END) AS Failed FROM #QAResults;
SELECT SUM(RecordCount) AS TotalRecords FROM (
SELECT COUNT(*) RecordCount FROM dbo.Customers UNION ALL SELECT COUNT(*) FROM dbo.Brands
UNION ALL SELECT COUNT(*) FROM dbo.Categories UNION ALL SELECT COUNT(*) FROM dbo.Models
UNION ALL SELECT COUNT(*) FROM dbo.Branches UNION ALL SELECT COUNT(*) FROM dbo.Vehicles
UNION ALL SELECT COUNT(*) FROM dbo.Employees UNION ALL SELECT COUNT(*) FROM dbo.Reservations
UNION ALL SELECT COUNT(*) FROM dbo.Rentals UNION ALL SELECT COUNT(*) FROM dbo.Payments
UNION ALL SELECT COUNT(*) FROM dbo.Maintenance) c;
SELECT v.PlateNumber,v.Mileage,l.ReturnDate,l.ReturnMileage FROM dbo.Vehicles v
JOIN dbo.Reservations r ON r.VehicleID=v.VehicleID JOIN dbo.Rentals l ON l.ReservationID=r.ReservationID
WHERE l.RentalID=@l104;
GO
