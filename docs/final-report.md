# Araç Kiralama Yönetim Sistemi — Nihai proje raporu

**VTYS dönem projesi | Efe Öztürk ve Arda Haktaniyan | 14 Aralık 2026**

Bu rapor, tasarım ve uygulama dokümanlarını birleştiren GitHub teslim taslağıdır. Tasarım ile SQL betikleri statik olarak karşılaştırılmıştır. Arda'nın çalışma zamanı sonuçları bildirim olarak aktarılmıştır; bağımsız SQL Server çalıştırması yapılmamıştır.

## Bölüm I — Tasarım

# Araç Kiralama Yönetim Sistemi — Veritabanı Tasarım Raporu

**VTYS dönem projesi | Tasarım: Efe Öztürk | Uygulama: Arda Haktaniyan | 14 Aralık 2026 | Sürüm 1.2 (tasarım, statik uyum kontrolü tamamlandı)**

## Yönetici özeti

Bu çalışma, araç kiralama şirketlerinde müşteri, araç, rezervasyon, kiralama, ödeme ve bakım süreçlerinin ilişkisel olarak yönetilmesini amaçlar. Tasarım Microsoft SQL Server için 11 tablo, 64 sütun ve 11 yabancı anahtar içerir. Ortak şartnamedeki 65 sütun ifadesi sütunların yeniden sayılmasıyla 64 olarak düzeltilmiştir. Arda 9 indeks, 5 trigger, 60 örnek veri ve 45 başarılı test bildirmiştir; uygulama betikleri incelenmiş olsa da çalışma zamanı sonuçları bağımsız doğrulanmamıştır.

## İçindekiler

- [Problem ve gereksinimler](design/requirements.md)
- [Kavramsal model ve ER](design/conceptual-model.md)
- [Mantıksal model](design/logical-model.md)
- [Fiziksel model ve UML](design/physical-model.md)
- [Normalizasyon](design/normalization.md)
- [Uyum kontrolü ve teslim](design/integration-checklist.md)


---

# 1. Problem tanımı ve gereksinim analizi

Araç kiralama şirketlerinde müşteri, araç, şube, rezervasyon, kiralama, ödeme ve bakım kayıtlarının dağınık tutulması; çift rezervasyon, bakımda olan aracın teslim edilmesi ve ödeme takibinde hatalara neden olabilir. CarRentalDB, bu bilgileri ilişkisel bir veritabanında merkezi ve tutarlı olarak yönetmeyi amaçlar.

| Aktör | İhtiyaç |
|---|---|
| Müşteri | Araç inceleme, tarih aralığı seçme, rezervasyon oluşturma |
| Çalışan | Rezervasyon takibi, teslim/iade, ödeme kaydı |
| Yönetici | Şube, çalışan, araç, marka, model, kategori ve bakım yönetimi |

| ID | Gereksinim | İlgili tablolar |
|---|---|---|
| FR-01 | Müşteri ve ehliyet bilgilerinin tutulması | Customers |
| FR-02 | Marka, kategori, model ve araç filosunun yönetimi | Brands, Categories, Models, Vehicles |
| FR-03 | Şube ve çalışan kayıtlarının tutulması | Branches, Employees, Vehicles |
| FR-04 | Tarih aralığına göre rezervasyon; onay çakışmasının önlenmesi | Reservations, Vehicles, Maintenance |
| FR-05 | Araç teslimi ve iadesi; kilometre takibi | Rentals, Reservations, Vehicles, Employees |
| FR-06 | Kiralama başına birden fazla ödeme kaydı | Payments, Rentals |
| FR-07 | Bakım planlama ve uygunluk kontrolü | Maintenance, Vehicles, Reservations, Rentals |
| TR-01 | PK, FK, UQ, CHECK, NOT NULL ve indekslerle bütünlük | Tüm tablolar |
| TR-02 | En az 3NF; Microsoft SQL Server, dbo şeması | Tüm tablolar |
| TR-03 | İşlem, çok satırlı değişiklik ve eşzamanlılık kontrolleri | İşlem tabloları |

Kapsam: 11 tablo; her kiralama bir rezervasyona dayanır. Teslim ve iade aynı şubededir; tarihler gün düzeyinde, fiyatlar TL cinsindedir. Ek hizmet, sigorta, gecikme cezası, şubeler arası transfer, kullanıcı hesabı/yetki altyapısı ve web arayüzü kapsam dışıdır. Aktörler kavramsaldır.


---

# 2. Kavramsal veri modeli

![ER diyagramı](design/er-diagram.svg)

Diyagram min–max gösterimi kullanır. Her alt varlık tam olarak bir üst varlığa bağlıdır (1); üst varlığın alt kaydı bulunmayabilir (0). 0..* sıfır veya çok, 0..1 sıfır veya bir demektir. Yabancı anahtarlar kavramsal diyagramda ayrı nitelik olarak tekrarlanmaz; ilişkilerle temsil edilir. Modelin bileşik benzersizliği marka ilişkisi ve ModelName üzerinden tanımlanır.

| Varlık | Anlamı |
|---|---|
| Customers | Müşteri |
| Brands | Marka |
| Categories | Araç kategorisi |
| Models | Araç modeli |
| Branches | Şube |
| Vehicles | Filo aracı |
| Employees | Çalışan |
| Reservations | Rezervasyon |
| Rentals | Gerçekleşen kiralama |
| Payments | Ödeme |
| Maintenance | Bakım dönemi |

| Üst varlık | Alt varlık | Üst uç | Alt uç | İlişki |
|---|---|---|---|---|
| Brands | Models | 1 | 0..* | marka |
| Categories | Models | 1 | 0..* | kategori |
| Models | Vehicles | 1 | 0..* | model |
| Branches | Vehicles | 1 | 0..* | filo |
| Branches | Employees | 1 | 0..* | çalışan |
| Customers | Reservations | 1 | 0..* | rezervasyon |
| Vehicles | Reservations | 1 | 0..* | araç |
| Reservations | Rentals | 1 | 0..1 | kiralamaya dönüşür |
| Employees | Rentals | 1 | 0..* | teslim |
| Rentals | Payments | 1 | 0..* | ödeme |
| Vehicles | Maintenance | 1 | 0..* | bakım |

Customers–Vehicles arasındaki zaman boyutlu N:N ilişki Reservations ile çözümlenir. Rentals–Reservations ilişkisi 1:0..1 olup her kiralama zorunlu olarak bir rezervasyona bağlıdır. Payments üzerinden bir kiralama için çoklu ödeme mümkündür. Tarih çakışmaları ve koşullu iş kuralları kardinaliteyle tek başına ifade edilemez; fiziksel modelde açıklanmıştır.


---

# 3. Mantıksal veri modeli

PK: birincil anahtar; FK: yabancı anahtar; UQ: alternatif benzersiz anahtar; ? : NULL olabilir.

- **Customers** (CustomerID [PK], FirstName, LastName, Email [UQ], Phone, DriverLicenseNo [UQ], BirthDate)
- **Brands** (BrandID [PK], BrandName [UQ])
- **Categories** (CategoryID [PK], CategoryName [UQ], Description [NULL])
- **Models** (ModelID [PK], BrandID [FK], CategoryID [FK], ModelName)
- **Branches** (BranchID [PK], BranchName, City, Address, Phone)
- **Vehicles** (VehicleID [PK], ModelID [FK], BranchID [FK], PlateNumber [UQ], ModelYear, Color, Mileage, DailyPrice, IsActive)
- **Employees** (EmployeeID [PK], BranchID [FK], FirstName, LastName, Email [UQ], Position, HireDate)
- **Reservations** (ReservationID [PK], CustomerID [FK], VehicleID [FK], StartDate, EndDate, ReservationDate, AgreedDailyPrice, Status)
- **Rentals** (RentalID [PK], ReservationID [FK,UQ], EmployeeID [FK], PickupDate, ReturnDate [NULL], PickupMileage, ReturnMileage [NULL])
- **Payments** (PaymentID [PK], RentalID [FK], Amount, PaymentDate, PaymentMethod)
- **Maintenance** (MaintenanceID [PK], VehicleID [FK], StartDate, EndDate, Description, Cost, Status)

Ek aday anahtar: Models(BrandID, ModelName).

| Alt tablo ve FK | Referans | Kardinalite (üst:alt) |
|---|---|---|
| Models.BrandID | Brands.BrandID | 1:0..* |
| Models.CategoryID | Categories.CategoryID | 1:0..* |
| Vehicles.ModelID | Models.ModelID | 1:0..* |
| Vehicles.BranchID | Branches.BranchID | 1:0..* |
| Employees.BranchID | Branches.BranchID | 1:0..* |
| Reservations.CustomerID | Customers.CustomerID | 1:0..* |
| Reservations.VehicleID | Vehicles.VehicleID | 1:0..* |
| Rentals.ReservationID | Reservations.ReservationID | 1:0..1 |
| Rentals.EmployeeID | Employees.EmployeeID | 1:0..* |
| Payments.RentalID | Rentals.RentalID | 1:0..* |
| Maintenance.VehicleID | Vehicles.VehicleID | 1:0..* |

Tüm FK alanları zorunludur; Rentals.ReservationID ayrıca UQ olduğundan bir rezervasyon en fazla bir kiralamaya dönüşür. Müşteri, araç ve şube bilgileri Rentals içinde tekrar saklanmaz.

**Kontrol:** 11 tablo, 64 sütun, 11 FK.


---

# 4. Fiziksel veri modeli

![UML sınıf diyagramı](design/uml-diagram.svg)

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


---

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


---

# Tasarım–uygulama uyum kontrolü

**Tarih:** 14 Aralık 2026  
**İncelenen uygulama:** PR #1, commit `bd3e8b5`  
**İncelenen tasarım:** PR #2, commit `200ab13`  
**Yöntem:** SQL betiklerinin ve tasarım dokümanlarının statik karşılaştırılması; SQL Server üzerinde bağımsız çalıştırma yapılmamıştır.

| Kontrol | Beklenen | İnceleme sonucu |
|---|---|---|
| Tablo | 11 | 11, eşleşiyor |
| Sütun | 64 | 64, ad, tip, sıra ve NULL özellikleri eşleşiyor |
| PK / FK | 11 / 11 | 11 / 11, ilişkiler uyumlu |
| UNIQUE / CHECK / DEFAULT | Fiziksel veri modeli | 8 / 15 / 5 tanım mevcut |
| Ek indeks | 9 | 9, kolon planıyla uyumlu |
| Trigger / yardımcı procedure | İş kuralları | 5 / 1 mevcut |
| Örnek veri | 60 | Betikte 60 kayıt hedefleniyor |
| Doğrulama testi | 45 | 45 numaralı senaryo mevcut; sonuçlar bağımsız çalıştırılmadı |

Örnek kayıt dağılımı: Customers 6, Brands 5, Categories 4, Models 6, Branches 3, Vehicles 8, Employees 4, Reservations 10, Rentals 4, Payments 5, Maintenance 5.

## İş kuralları ve doğrulama

Test 1–17 temel kısıtları ve tarih kontrollerini; 18–35 rezervasyon, bakım, teslim/iade kurallarını; 36 çok satırlı çakışmayı; 37–45 geçerli işlemleri, sınır tarihlerini, otomatik kilometreyi, ek ödemeyi ve fiyat geçmişini kapsar. Testler ayrı transaction'larda geri alınır. IDENTITY sayaçlarında boşluk kalabilir. Eşzamanlı oturum testi kapsam dışıdır. İş kuralı betiği transaction kapsamlı uygulama kilidi kullanır ve olası deadlock için yeniden deneme gereksinimini açıklar.

Arda 45/45 başarılı sonuç bildirmiştir. GitHub'daki test betiği incelenmiş, ancak bu sonuç SQL Server üzerinde bağımsız olarak tekrar üretilmemiştir. Gerçek test çıktısı veya ekran görüntüsü final tesliminde eklenebilir.

## Sonuç

Şema ve fiziksel tasarım statik olarak uyumludur. PR #1 Efe, PR #2 Arda tarafından onaylanmış ve main dalına birleştirilmiştir. Ortak rapor ve betik ekleri nihai teslim için hazırlanmıştır; çalışma zamanı doğrulaması ve ekip teslim öncesi son kontrolü ayrıdır.


---

## Kaynaklar

- Yönergeler.docx, tasarım aşaması ve değerlendirme/teslim kuralları.
- VTYS_Arac_Kiralama_Ortak_Tasarim_v1.docx, 13 Aralık 2026, s. 1–5.
- Arda’nın 14 Aralık 2026 tarihinde kullanıcı tarafından aktarılan uygulama durum mesajı.


## Bölüm II — SQL Server uygulaması

CarRentalDB, Microsoft SQL Server üzerinde dbo şemasıyla tasarlanmıştır. Betikler aşağıdaki sırada, yeni ve boş test ortamında çalıştırılır. 11 tablo, 64 sütun, 11 PK/FK, 8 UNIQUE, 15 CHECK, 5 DEFAULT, 9 ek indeks, 5 trigger ve 1 yardımcı procedure betiklerde yer alır.

- Tablolar ve kısıtlar: PK, FK, UNIQUE, NOT NULL, CHECK ve DEFAULT ile bütünlük.
- İndeksler: FK erişimi ve rezervasyon/bakım tarih aralığı sorguları.
- İş kuralları: doğum/işe giriş tarihi, rezervasyon ve bakım çakışmaları, teslim/iade, kilometre güncellemesi. Transaction kapsamlı uygulama kilidi ile ilgili kontroller sıralanır; deadlock yeniden deneme gerektirebilir.
- Örnek veriler: 11 tablo için toplam 60 kurgusal kayıt hedefi.
- Testler: 45 pozitif ve negatif senaryo; ayrı transaction ve rollback. Eşzamanlı oturum testi yoktur.

### 1. 01_create_database.sql

[Kaynak betik](../database/01_create_database.sql)

```sql
CREATE DATABASE CarRentalDB;
GO

USE CarRentalDB;
GO
```

### 2. 02_create_tables.sql

[Kaynak betik](../database/02_create_tables.sql)

```sql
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
```

### 3. 03_create_indexes.sql

[Kaynak betik](../database/03_create_indexes.sql)

```sql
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
```

### 4. 04_business_rules.sql

[Kaynak betik](../database/04_business_rules.sql)

```sql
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
```

### 5. 05_insert_sample_data.sql

[Kaynak betik](../database/05_insert_sample_data.sql)

```sql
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
```

### 6. 06_validation_tests.sql

[Kaynak betik](../database/06_validation_tests.sql)

```sql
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
```

## Bölüm III — Uyum, değerlendirme ve teslim

# Tasarım–uygulama uyum kontrolü

**Tarih:** 14 Aralık 2026  
**İncelenen uygulama:** PR #1, commit `bd3e8b5`  
**İncelenen tasarım:** PR #2, commit `200ab13`  
**Yöntem:** SQL betiklerinin ve tasarım dokümanlarının statik karşılaştırılması; SQL Server üzerinde bağımsız çalıştırma yapılmamıştır.

| Kontrol | Beklenen | İnceleme sonucu |
|---|---|---|
| Tablo | 11 | 11, eşleşiyor |
| Sütun | 64 | 64, ad, tip, sıra ve NULL özellikleri eşleşiyor |
| PK / FK | 11 / 11 | 11 / 11, ilişkiler uyumlu |
| UNIQUE / CHECK / DEFAULT | Fiziksel veri modeli | 8 / 15 / 5 tanım mevcut |
| Ek indeks | 9 | 9, kolon planıyla uyumlu |
| Trigger / yardımcı procedure | İş kuralları | 5 / 1 mevcut |
| Örnek veri | 60 | Betikte 60 kayıt hedefleniyor |
| Doğrulama testi | 45 | 45 numaralı senaryo mevcut; sonuçlar bağımsız çalıştırılmadı |

Örnek kayıt dağılımı: Customers 6, Brands 5, Categories 4, Models 6, Branches 3, Vehicles 8, Employees 4, Reservations 10, Rentals 4, Payments 5, Maintenance 5.

## İş kuralları ve doğrulama

Test 1–17 temel kısıtları ve tarih kontrollerini; 18–35 rezervasyon, bakım, teslim/iade kurallarını; 36 çok satırlı çakışmayı; 37–45 geçerli işlemleri, sınır tarihlerini, otomatik kilometreyi, ek ödemeyi ve fiyat geçmişini kapsar. Testler ayrı transaction'larda geri alınır. IDENTITY sayaçlarında boşluk kalabilir. Eşzamanlı oturum testi kapsam dışıdır. İş kuralı betiği transaction kapsamlı uygulama kilidi kullanır ve olası deadlock için yeniden deneme gereksinimini açıklar.

Arda 45/45 başarılı sonuç bildirmiştir. GitHub'daki test betiği incelenmiş, ancak bu sonuç SQL Server üzerinde bağımsız olarak tekrar üretilmemiştir. Gerçek test çıktısı veya ekran görüntüsü final tesliminde eklenebilir.

## Sonuç

Şema ve fiziksel tasarım statik olarak uyumludur. PR #1 Efe, PR #2 Arda tarafından onaylanmış ve main dalına birleştirilmiştir. Ortak rapor ve betik ekleri nihai teslim için hazırlanmıştır; çalışma zamanı doğrulaması ve ekip teslim öncesi son kontrolü ayrıdır.


Hocanın yönergesine göre ekran görüntüleri isteğe bağlıdır. Varsa gerçek SQL Server test çıktıları eklenmeli, iki ekip üyesi nihai raporu kontrol ederek MS Teams'e 20 Aralık 2026 saat 23:59'a kadar ayrı ayrı yüklemelidir.
