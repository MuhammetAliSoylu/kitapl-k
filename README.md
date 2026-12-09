# Kitaplığım

Okuduğun kitapları takip etmeni sağlayan bir sanal kütüphane uygulaması. Flutter ve Dart ile geliştirildi. Kitapları Google Books üzerinden arayıp ekleyebilir, okuma durumunu ve puanını tutabilir, istatistiklerini grafiklerle görebilirsin.


## Özellikler

- **Kitap arama:** Kitap adı yazıldığında Google Books API'den sonuçlar gelir. Kapak, yazar, tür ve sayfa sayısı otomatik alınır. Kitap "Okunuyor", "Okunacak" veya "Okundu" olarak eklenir.
- **Ana menü**
  - Şu an okunan kitaplar (sağa kaydırılır, kaldığın sayfa güncellenir).
  - Günlük okuma saati hatırlatması (açma/kapama ve saat seçimi).
  - Kaydırmalı istatistik özeti.
- **Kütüphanem**
  - 3'lü kitap ızgarası.
  - Kitap veya yazara göre arama.
  - Duruma, türe ve puana göre filtreleme.
  - Kitap detayında 1-5 puan, sayfa takibi ve 2.000 karakterlik yazı kısmı .
- **İstatistik**
  - Okuma durumu dağılımı.
  - Okunan kitapların tür oranları.
  - En sevilen yazar ve tür.
  - Aylık okunan kitap sayısı.
  - Puan dağılımı.
- **Ayarlar:** Açık, koyu veya sistem teması. Verileri sıfırlama.
- Veriler yalnızca telefonda saklanır (hesap veya internet gerekmez, kitap araması hariç).

## Kullanılan teknolojiler

| Teknoloji | Kullanım |
|---|---|
| Dart, Flutter | Uygulama ve arayüz |
| `sqflite` | Yerel SQLite veritabanı |
| `http` | Google Books API istekleri |
| `fl_chart` | Halka grafikler |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | Günlük bildirim |
| `shared_preferences` | Alarm saati ve tema tercihi |

## Proje yapısı

```
lib/
  main.dart            Başlangıç, alt menü, tema
  models.dart          Kitap veri yapısı
  store.dart           Veritabanı ve istatistik hesapları
  books_api.dart       Google Books bağlantısı
  config.dart          API anahtarı
  home_page.dart       Ana menü
  library_page.dart    Kütüphanem
  stats_page.dart      İstatistik
  book_detail.dart     Kitap detayı (puan, sayfa, not)
  settings.dart        Ayarlar
  notifications.dart   Günlük bildirim
  widgets.dart         Ortak bileşenler ve grafikler
```

## Kurulum ve çalıştırma

Gereksinimler: Flutter SDK, JDK 17 ve Android SDK.

```bash
flutter pub get
flutter run
```

Android için APK üretmek:

```bash
flutter build apk --release
```

APK `build/app/outputs/flutter-apk/app-release.apk` yoluna çıkar.
