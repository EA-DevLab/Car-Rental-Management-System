# 6. Tasarım–uygulama uyum kontrolü

Durum: Tasarım şartnamesi üzerinden hazırlanmıştır. SQL betikleri GitHub main dalında bulunmadığından bağımsız uygulama kontrolü beklenmektedir.

| Kontrol | Beklenen | Durum |
|---|---|---|
| Tablo / sütun / FK | 11 / 64 / 11 | Tasarımda sayıldı; SQL bekleniyor |
| İndeks | 9 ek indeks (aday plan) | Arda 9 bildirdi; SQL bekleniyor |
| Trigger | İş kurallarını sağlayan trigger/procedure | Arda 5 trigger bildirdi; SQL bekleniyor |
| Örnek kayıt | Her tabloya yeterli veri | Arda toplam 60 bildirdi; SQL bekleniyor |
| Testler | Pozitif/negatif doğrulama | Arda 45/45 başarılı bildirdi; test kanıtı bekleniyor |
| Veri tipi / NULL / PK / FK / UQ / CHECK / DEFAULT | Fiziksel sözlükle eşleşme | Bekliyor |
| ER/UML kardinaliteleri | 11 ilişki; Rentals.ReservationID UNIQUE | Bekliyor |

Önerilen kontrol senaryoları: mükerrer plaka/e-posta/ehliyet, hatalı FK, negatif ödeme/km, geçersiz tarihler, çakışan rezervasyon ve bakım (iki yön), bitişi geçmiş InProgress bakım, ikinci açık kiralama, farklı şube çalışanı, iptal/değişiklik engeli, geçerli iade ve çoklu ödeme, çok satırlı INSERT/UPDATE ve eşzamanlı rezervasyon. Bunlar yeniden çalıştırılmış testler değildir.

Arda SQL betiklerini ve sonuçlarını yükledikten sonra tablo ve sütun adları, tipler, kısıtlar, indeksler, trigger'lar ve test kapsamı bu dosyalarla karşılaştırılmalı. Fark varsa ortak tasarım belgesi ve ER/UML birlikte güncellenmeli. Son rapora CREATE DATABASE/TABLE, INSERT, iş kuralları açıklamaları ve varsa ekran görüntüleri dahil edilmeli. Her ekip üyesi nihai projeyi 20 Aralık 2026 23:59'a kadar MS Teams'e yüklemelidir.
