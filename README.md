# Araç Kiralama Yönetim Sistemi

Microsoft SQL Server üzerinde geliştirilen VTYS dönem projesi. Müşteri, araç, şube, rezervasyon, kiralama, ödeme ve bakım verilerini ilişkisel bir modelle yönetir.

## Ekip

| Üye | Sorumluluk |
|---|---|
| Efe Öztürk | Gereksinim analizi, ER/UML, mantıksal ve fiziksel model, normalizasyon, tasarım raporu |
| Arda Haktaniyan | SQL Server uygulaması, indeksler, iş kuralları, örnek veriler ve testler |

## Proje kapsamı

- 11 tablo, 64 sütun, 11 PK, 11 FK
- En az 3NF hedefleyen ilişkisel tasarım
- 9 ek indeks, 5 trigger, 1 yardımcı stored procedure
- 60 örnek kayıt, 45 doğrulama senaryosu

## Veri modelleri

[ER diyagramı](docs/design/er-diagram.svg) · [UML diyagramı](docs/design/uml-diagram.svg)

![ER diyagramı](docs/design/er-diagram.svg)

## Kurulum ve çalıştırma

Microsoft SQL Server ve SQL Server Management Studio (SSMS) gereklidir. Yeni, boş bir test veritabanında betikleri aşağıdaki sırayla çalıştırın. İlk betik CarRentalDB oluşturur; aynı isimde mevcut veritabanını silmeyin veya üzerine yazmayın.

| Sıra | Betik | Amaç |
|---|---|---|
| 1 | [01_create_database.sql](database/01_create_database.sql) | Veritabanı oluşturma |
| 2 | [02_create_tables.sql](database/02_create_tables.sql) | Tablolar ve kısıtlar |
| 3 | [03_create_indexes.sql](database/03_create_indexes.sql) | İndeksler |
| 4 | [04_business_rules.sql](database/04_business_rules.sql) | Trigger ve procedure |
| 5 | [05_insert_sample_data.sql](database/05_insert_sample_data.sql) | Örnek veriler |
| 6 | [06_validation_tests.sql](database/06_validation_tests.sql) | Doğrulama testleri |

Son betiği yeni sorgu penceresinde bütün olarak çalıştırın. Testler transaction ile geri alınır; eşzamanlılık testi içermez. Arda'nın bildirimi 45 başarılı, 0 başarısız testtir; bağımsız SQL Server tekrar çalıştırması yapılmamıştır.

## Dokümantasyon

- [Nihai proje raporu](docs/final-report.md)
- [Tasarım raporu](docs/design/design-report.md)
- [Gereksinimler](docs/design/requirements.md)
- [Kavramsal model](docs/design/conceptual-model.md)
- [Mantıksal model](docs/design/logical-model.md)
- [Fiziksel model](docs/design/physical-model.md)
- [Normalizasyon](docs/design/normalization.md)
- [Tasarım–uygulama uyum kontrolü](docs/design/integration-checklist.md)

Tasarım ve uygulama PR'ları karşılıklı inceleme sonrası main dalında birleştirilmiştir.
