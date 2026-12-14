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
