# 5. Normalizasyon (1NF → 2NF → 3NF)

Amaç veri tekrarını ve ekleme, silme, güncelleme anomalilerini azaltmaktır. Fonksiyonel bağımlılık X → Y, aynı X değerine sahip satırlarda Y değerinin aynı olmasını ifade eder. Aday anahtar, satırı benzersiz belirleyen minimal sütun kümesidir.

## Örnek başlangıç ilişkisi

RezervasyonOdeme(ReservationID, PaymentID, CustomerID, CustomerName, VehicleID, PlateNumber, ModelID, ModelName, BrandID, BrandName, StartDate, EndDate, Amount).

Bir rezervasyon birden fazla ödeme içerebilir. Örnek ödeme içeren satırlar için PaymentID tek başına aday anahtardır; (ReservationID, PaymentID) minimal değildir. Bu örnek yalnızca ödemeli kayıtların birleştirilmiş görünümüdür, ödemesiz rezervasyonları temsil etmez.

| PaymentID | ReservationID | CustomerID | CustomerName | VehicleID | PlateNumber | ModelID | BrandID | BrandName | Amount |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 101 | 7 | Örnek Müşteri | 10 | 06 ABC 123 | 3 | 2 | Örnek Marka | 500 |
| 2 | 101 | 7 | Örnek Müşteri | 10 | 06 ABC 123 | 3 | 2 | Örnek Marka | 700 |

Değerler açıklama amaçlı kurgusaldır, SQL Server örnek veri sonuçları değildir.

### 1NF

Tek bir hücrede ödeme listesi tutulmaz; her ödeme ayrı satırdır. Ad ve soyad ayrı nitelikler, her tarih ve tutar tek değerdir. Böylece tekrar eden gruplar kaldırılır ve alanlar tanımlı kullanım açısından atomiktir.

### 2NF

1NF sağlanmalı ve anahtar olmayan alanlar hiçbir aday anahtarın gerçek alt kümesine bağımlı olmamalıdır. Başlangıç örneğinin tek sütunlu PaymentID aday anahtarında kısmi bağımlılık yoktur; yapay bileşik anahtar üzerinden 2NF ihlali iddia edilmez. Models tablosunda bileşik aday anahtar (BrandID, ModelName) vardır; ModelID ve CategoryID bu birleşimle belirlenir, BrandID veya ModelName tek başına bunları belirlemez (şartnamedeki varsayım). Dolayısıyla kısmi bağımlılık yoktur.

### 3NF

Her önemsiz olmayan X → A bağımlılığında X süper anahtar veya A bir aday anahtarın parçası olmalıdır. Örnekte PaymentID → ReservationID → CustomerID → CustomerName; ReservationID → VehicleID → PlateNumber, ModelID; ModelID → BrandID → BrandName zincirleri geçişli bağımlılıklar içerir. Müşteri, marka, model ve araç bilgileri ayrı tablolara ayrılır. Gerçekleşen kiralama Rentals, ödemeler Payments içinde tutulur; ödeme, kiralama ve rezervasyon anahtarları üzerinden bağlanır. Şube ve kategori bilgileri de kendi tablolarında saklanır. Böylece bir marka adı değiştiğinde tek Brands kaydı güncellenir; henüz aracı olmayan marka veya henüz ödeme almamış kiralama bağımsız saklanabilir.

## Tablo bazında aday anahtarlar ve fonksiyonel bağımlılıklar

Aşağıdaki bağımlılıklar şartnamenin iş kurallarına göredir; örnek veride rastlantısal olarak görülen eşitlikler ek bağımlılık kabul edilmemiştir.

| Tablo | Aday anahtarlar | Fonksiyonel bağımlılıklar (belirleyici → kalan nitelikler) |
|---|---|---|
| Customers | CustomerID; Email; DriverLicenseNo | CustomerID → FirstName, LastName, Email, Phone, DriverLicenseNo, BirthDate; Email → CustomerID, FirstName, LastName, Phone, DriverLicenseNo, BirthDate; DriverLicenseNo → CustomerID, FirstName, LastName, Email, Phone, BirthDate |
| Brands | BrandID; BrandName | BrandID → BrandName; BrandName → BrandID |
| Categories | CategoryID; CategoryName | CategoryID → CategoryName, Description; CategoryName → CategoryID, Description |
| Models | ModelID; BrandID + ModelName | ModelID → BrandID, CategoryID, ModelName; BrandID + ModelName → ModelID, CategoryID |
| Branches | BranchID | BranchID → BranchName, City, Address, Phone |
| Vehicles | VehicleID; PlateNumber | VehicleID → ModelID, BranchID, PlateNumber, ModelYear, Color, Mileage, DailyPrice, IsActive; PlateNumber → VehicleID, ModelID, BranchID, ModelYear, Color, Mileage, DailyPrice, IsActive |
| Employees | EmployeeID; Email | EmployeeID → BranchID, FirstName, LastName, Email, Position, HireDate; Email → EmployeeID, BranchID, FirstName, LastName, Position, HireDate |
| Reservations | ReservationID | ReservationID → CustomerID, VehicleID, StartDate, EndDate, ReservationDate, AgreedDailyPrice, Status |
| Rentals | RentalID; ReservationID | RentalID → ReservationID, EmployeeID, PickupDate, ReturnDate, PickupMileage, ReturnMileage; ReservationID → RentalID, EmployeeID, PickupDate, ReturnDate, PickupMileage, ReturnMileage |
| Payments | PaymentID | PaymentID → RentalID, Amount, PaymentDate, PaymentMethod |
| Maintenance | MaintenanceID | MaintenanceID → VehicleID, StartDate, EndDate, Description, Cost, Status |

Her tabloda alanlar atomiktir; tek sütunlu aday anahtarlarda kısmi bağımlılık yoktur. Models için bileşik aday anahtar ayrıca kontrol edilmiştir. Tanımlanan bağımlılıkların belirleyicileri aday anahtardır; başka bir anahtar olmayan niteliğin anahtar olmayan niteliği belirlediği bir iş kuralı tanımlanmamıştır. Bu nedenle belirtilen varsayımlar altında 11 tablo 3NF koşulunu karşılar. AgreedDailyPrice mevcut DailyPrice kopyası değil tarihsel işlem niteliğidir; türetilmiş toplam ücret, ödeme toplamı ve müsaitlik ayrıca saklanmaz. PK/FK ile birleştirmelerde referans bütünlüğü korunur; ödeme içermeyen kayıtlar için gerektiğinde LEFT JOIN kullanılır.
