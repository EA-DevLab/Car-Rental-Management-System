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
