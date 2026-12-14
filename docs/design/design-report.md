# Araç Kiralama Yönetim Sistemi — Veritabanı Tasarım Raporu

**VTYS dönem projesi | Tasarım: Efe Öztürk | Uygulama: Arda Haktaniyan | 14 Aralık 2026 | Sürüm 1.2 (tasarım, statik uyum kontrolü tamamlandı)**

## Yönetici özeti

Bu çalışma, araç kiralama şirketlerinde müşteri, araç, rezervasyon, kiralama, ödeme ve bakım süreçlerinin ilişkisel olarak yönetilmesini amaçlar. Tasarım Microsoft SQL Server için 11 tablo, 64 sütun ve 11 yabancı anahtar içerir. Ortak şartnamedeki 65 sütun ifadesi sütunların yeniden sayılmasıyla 64 olarak düzeltilmiştir. Arda 9 indeks, 5 trigger, 60 örnek veri ve 45 başarılı test bildirmiştir; uygulama betikleri incelenmiş olsa da çalışma zamanı sonuçları bağımsız doğrulanmamıştır.

## İçindekiler

- [Problem ve gereksinimler](requirements.md)
- [Kavramsal model ve ER](conceptual-model.md)
- [Mantıksal model](logical-model.md)
- [Fiziksel model ve UML](physical-model.md)
- [Normalizasyon](normalization.md)
- [Uyum kontrolü ve teslim](integration-checklist.md)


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

![ER diyagramı](er-diagram.svg)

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
