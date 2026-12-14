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
