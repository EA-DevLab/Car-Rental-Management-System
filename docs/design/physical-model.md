# 4. Fiziksel veri modeli

![UML sınıf diyagramı](uml-diagram.svg)

Microsoft SQL Server / CarRentalDB / dbo. Bütün PK sütunları INT IDENTITY(1,1); FK davranışı ON DELETE NO ACTION ve ON UPDATE NO ACTION olarak tasarlanmıştır. UML sınıfları tablo yapılarını, ilişki uçları çoklukları gösterir. Diyagramdaki sınıf düzeyi iş kuralları aşağıdaki sözlükte tamamlanmıştır.

## dbo.Customers

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| CustomerID | INT | Hayır | PK, IDENTITY(1,1) |
| FirstName | NVARCHAR(50) | Hayır | — |
| LastName | NVARCHAR(50) | Hayır | — |
| Email | NVARCHAR(100) | Hayır | UQ |
| Phone | NVARCHAR(20) | Hayır | — |
| DriverLicenseNo | NVARCHAR(30) | Hayır | UQ |
| BirthDate | DATE | Hayır | — |

**Kısıtlar:** Email ve DriverLicenseNo benzersiz; BirthDate gelecekte olamaz (işlem kontrolü).

## dbo.Brands

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| BrandID | INT | Hayır | PK, IDENTITY(1,1) |
| BrandName | NVARCHAR(50) | Hayır | UQ |

**Kısıtlar:** BrandName benzersiz.

## dbo.Categories

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| CategoryID | INT | Hayır | PK, IDENTITY(1,1) |
| CategoryName | NVARCHAR(50) | Hayır | UQ |
| Description | NVARCHAR(250) | Evet | — |

**Kısıtlar:** CategoryName benzersiz; Description NULL olabilir.

## dbo.Models

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| ModelID | INT | Hayır | PK, IDENTITY(1,1) |
| BrandID | INT | Hayır | FK → Brands.BrandID |
| CategoryID | INT | Hayır | FK → Categories.CategoryID |
| ModelName | NVARCHAR(50) | Hayır | — |

**Kısıtlar:** UNIQUE (BrandID, ModelName); her model tek marka ve kategoriye bağlıdır.

## dbo.Branches

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| BranchID | INT | Hayır | PK, IDENTITY(1,1) |
| BranchName | NVARCHAR(100) | Hayır | — |
| City | NVARCHAR(50) | Hayır | — |
| Address | NVARCHAR(250) | Hayır | — |
| Phone | NVARCHAR(20) | Hayır | — |

**Kısıtlar:** BranchName ve City tek başına benzersiz değildir.

## dbo.Vehicles

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| VehicleID | INT | Hayır | PK, IDENTITY(1,1) |
| ModelID | INT | Hayır | FK → Models.ModelID |
| BranchID | INT | Hayır | FK → Branches.BranchID |
| PlateNumber | NVARCHAR(15) | Hayır | UQ |
| ModelYear | SMALLINT | Hayır | — |
| Color | NVARCHAR(30) | Hayır | — |
| Mileage | INT | Hayır | — |
| DailyPrice | DECIMAL(10,2) | Hayır | — |
| IsActive | BIT | Hayır | — |

**Kısıtlar:** PlateNumber benzersiz; Mileage >= 0; DailyPrice > 0; ModelYear BETWEEN 1900 AND 2100; IsActive DEFAULT 1.

## dbo.Employees

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| EmployeeID | INT | Hayır | PK, IDENTITY(1,1) |
| BranchID | INT | Hayır | FK → Branches.BranchID |
| FirstName | NVARCHAR(50) | Hayır | — |
| LastName | NVARCHAR(50) | Hayır | — |
| Email | NVARCHAR(100) | Hayır | UQ |
| Position | NVARCHAR(50) | Hayır | — |
| HireDate | DATE | Hayır | — |

**Kısıtlar:** Email benzersiz; HireDate gelecekte olamaz (işlem kontrolü).

## dbo.Reservations

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| ReservationID | INT | Hayır | PK, IDENTITY(1,1) |
| CustomerID | INT | Hayır | FK → Customers.CustomerID |
| VehicleID | INT | Hayır | FK → Vehicles.VehicleID |
| StartDate | DATE | Hayır | — |
| EndDate | DATE | Hayır | — |
| ReservationDate | DATETIME2(0) | Hayır | — |
| AgreedDailyPrice | DECIMAL(10,2) | Hayır | — |
| Status | NVARCHAR(20) | Hayır | — |

**Kısıtlar:** EndDate > StartDate; AgreedDailyPrice > 0; Status IN (Pending, Confirmed, Cancelled), DEFAULT Pending; ReservationDate DEFAULT SYSDATETIME().

## dbo.Rentals

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| RentalID | INT | Hayır | PK, IDENTITY(1,1) |
| ReservationID | INT | Hayır | FK,UQ → Reservations.ReservationID |
| EmployeeID | INT | Hayır | FK → Employees.EmployeeID |
| PickupDate | DATE | Hayır | — |
| ReturnDate | DATE | Evet | — |
| PickupMileage | INT | Hayır | — |
| ReturnMileage | INT | Evet | — |

**Kısıtlar:** ReservationID benzersiz; PickupMileage >= 0; ReturnDate ve ReturnMileage birlikte NULL veya birlikte dolu; ReturnDate >= PickupDate; ReturnMileage >= PickupMileage.

## dbo.Payments

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| PaymentID | INT | Hayır | PK, IDENTITY(1,1) |
| RentalID | INT | Hayır | FK → Rentals.RentalID |
| Amount | DECIMAL(10,2) | Hayır | — |
| PaymentDate | DATETIME2(0) | Hayır | — |
| PaymentMethod | NVARCHAR(20) | Hayır | — |

**Kısıtlar:** Amount > 0; PaymentMethod IN (Cash, Card, Transfer); PaymentDate DEFAULT SYSDATETIME().

## dbo.Maintenance

| Alan | Veri tipi | NULL | Anahtar / ek özellik |
|---|---|---|---|
| MaintenanceID | INT | Hayır | PK, IDENTITY(1,1) |
| VehicleID | INT | Hayır | FK → Vehicles.VehicleID |
| StartDate | DATE | Hayır | — |
| EndDate | DATE | Hayır | — |
| Description | NVARCHAR(250) | Hayır | — |
| Cost | DECIMAL(10,2) | Hayır | — |
| Status | NVARCHAR(20) | Hayır | — |

**Kısıtlar:** EndDate > StartDate; Cost >= 0; Status IN (Planned, InProgress, Completed, Cancelled), DEFAULT Planned.

## Tablolar arası iş kuralları

| ID | Kural ve tasarım yaklaşımı |
|---|---|
| BR-01 | Tarih aralığı [StartDate, EndDate); çakışma A.StartDate < B.EndDate AND B.StartDate < A.EndDate. Ardışık tarihler geçerlidir. |
| BR-02 | Sadece Confirmed rezervasyon takvimi bloke eder. Onayda aktif araç, diğer Confirmed rezervasyonlar ve Planned/InProgress bakımlar kontrol edilir. Pending/Cancelled bloke etmez. |
| BR-03 | Planned/InProgress bakım, onaylı rezervasyon ve diğer aktif bakım dönemleriyle çakışamaz. InProgress geçişinde açık kiralama olmamalıdır; kontroller iki yönlüdür. |
| BR-04 | Teslimde Confirmed rezervasyon, aktif araç, PickupDate = StartDate, aynı şubeden çalışan ve açık başka kiralama olmaması gerekir. Teslim tarihinde planlı/başlamış bakım engeldir; InProgress bakım bitiş tarihi geçmiş olsa da teslim engellenir. |
| BR-05 | Teslim kilometresi güncel araç kilometresinden alınır; iadede tarih ve km birlikte girilir, km düşemez, Vehicles.Mileage güncellenir. |
| BR-06 | Kiralama oluşmuş rezervasyon iptal edilemez; araç, tarih veya fiyat değiştirilemez. Kiralama tamamlandığında rezervasyon Confirmed kalır. |
| BR-07 | AgreedDailyPrice rezervasyon anındaki fiyatı korur. Planlanan ücret DATEDIFF(day, StartDate, EndDate) × AgreedDailyPrice; ödeme toplamı SUM(Amount) ile hesaplanır. |
| BR-08 | Açık kiralama ReturnDate IS NULL ile belirlenir. IsActive yalnızca filoda aktifliği ifade eder, müsaitlik ayrı saklanmaz. |

Tablo içi kurallar CHECK/UQ/FK; tablolar arası kurallar işlem ve set tabanlı trigger/procedure ile sağlanmalıdır. INSERT ve UPDATE, çok satırlı değişiklik ve eşzamanlılık için tutarlı kilitleme/transaction gerekir. Bunlar tasarım hedefleridir, mevcut SQL betiklerinde henüz bağımsız doğrulanmamıştır.

## İndeks planı

FK aramalarını desteklemek ve tarih çakışması sorgularını hızlandırmak hedeflenir. PK/UQ ile zaten karşılanan indeksler tekrarlanmaz. Aşağıdaki dokuz indeks, şartnameden türetilen aday plandır; gerçek indeks adları ve kolon sıraları Arda'nın SQL betikleriyle doğrulanacaktır.

| Tablo | Aday indeks kolonları |
|---|---|
| Models | CategoryID |
| Vehicles | ModelID |
| Vehicles | BranchID |
| Employees | BranchID |
| Reservations | CustomerID |
| Reservations | VehicleID, Status, StartDate, EndDate |
| Rentals | EmployeeID |
| Payments | RentalID |
| Maintenance | VehicleID, Status, StartDate, EndDate |

Models.BrandID için UNIQUE(BrandID, ModelName), Rentals.ReservationID için UNIQUE(ReservationID) zaten önde gelen anahtar sağlar. Arda 9 indeks ve 5 trigger bildirmiştir; bunların isimleri/içerikleri mevcut kaynaklardan doğrulanamaz.
