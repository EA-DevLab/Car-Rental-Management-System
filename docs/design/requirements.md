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
