# Focus Pomodoro — Proje Özeti

Bu doküman, Pomodoro + çalışma planlama uygulamasının kurulumu, mimarisi ve özellikleri için özet bilgi içerir.

## Teknoloji Yığını

| Katman | Seçim |
|--------|--------|
| Framework | Flutter (SDK ^3.10) |
| Durum yönetimi | Riverpod (`NotifierProvider`, `StateProvider`) |
| Yerel depolama | Hive + `hive_flutter` |
| Bildirimler | `flutter_local_notifications` |
| Grafikler | `fl_chart` |
| Titreşim | `vibration` |
| Kimlik / tarih | `uuid`, `intl` |

## Proje Yapısı

```
lib/
├── main.dart                 # Hive init, seed dersler, bildirim izni, ProviderScope overrides
├── app.dart                  # MaterialApp, tema (açık/koyu/sistem + vurgu rengi)
├── core/
│   ├── constants/            # app_constants, hive_type_ids
│   ├── hive/                 # hive_boxes, hive_init (adapter kaydı + kutu açma)
│   ├── notifications/      # NotificationService
│   ├── providers/            # storage_providers (override edilen DI)
│   ├── theme/                # AppTheme
│   ├── utils/                # app_date_utils, duration_format_utils
│   └── widgets/              # AppCard, SectionHeader
└── features/
    ├── shell/                # main_shell_screen (alt navigasyon + IndexedStack)
    ├── timer/                # Pomodoro mantığı, StudySession, oturum servisi, Home
    ├── courses/              # Course modeli, CRUD, ders ekranı
    ├── planner/              # StudyPlan, günlük/haftalık/aylık plan ekranı
    ├── statistics/           # İstatistik servisi ve grafik ekranı
    ├── motivation/           # Focus Tree modeli, mantık, kart
    └── settings/             # UserSettings, Hive, ayarlar ekranı
```

## Hive Modelleri ve Type ID’ler

| Type ID | Model |
|---------|--------|
| 0 | `Course` |
| 1 | `StudySession` |
| 2 | `StudyPlan` |
| 3 | `UserSettings` |
| 4 | `FocusTreeState` |

Kutular: `courses`, `study_sessions`, `study_plans`, `user_settings`, `focus_tree`.

## Ana Özellikler

### Pomodoro sayacı (`PomodoroNotifier`)

- Varsayılan: 25 dk çalışma, 5 dk mola (ayarlardan değişir).
- Başlat / duraklat / sürdür / sıfırla.
- Çalışma bitince: oturum kaydı, plan tamamlanan dakika, Focus Tree güncelleme, bildirim + titreşim (ayara bağlı), otomatik **mola** başlatma.
- Mola bitince: bildirim + titreşim, **çalışmaya hazır** (idle) — otomatik çalışma başlamaz.
- Zaman gösterimi MM:SS, dairesel ilerleme (`TimerRing`).

### Dersler

- Alanlar: ad, renk, günlük/haftalık hedef, `createdAt`.
- İlk kurulumda örnek dersler seed edilir (Matematik, Programlama, Veri Yapıları, İngilizce).
- Ana sayfada ders seçimi zorunlu; liste/düzenleme/silme Dersler sekmesinde.

### Planlama

- **Günlük:** Tarih seçimi, ders başına planlanan dakika kaydı; gerçekleşen süre oturumlardan türetilir.
- **Haftalık:** Hafta içi gün seçimi, planlanan/gerçekleşen özet.
- **Aylık özet:** Ay seçimi, planlanan vs gerçekleşen toplam, ders bazlı pasta grafik.

### İstatistikler

- Günlük / haftalık / aylık çalışma toplamları.
- Son 7 gün çubuk grafik; haftalık ders dağılımı pasta grafik.
- Bu hafta planlanan vs gerçekleşen çubuğu.
- Aylık pomodoro sayısı, en çok çalışılan ders (ay).

### Focus Tree (motivasyon)

- Günlük ilerleme: tamamlanan çalışma / günlük hedef (%).
- Hedef kaynağı: bugün için plan varsa planlanan toplam; yoksa tüm derslerin günlük hedef toplamı.
- Seviye eşikleri: %25 filiz, %50 büyüme, %75 yaprak, %100 tam ağaç.
- “Su”: tamamlanan pomodoro sayısı (günlük).
- %100’e ulaşınca SnackBar kutlaması (ana sayfa).

### Bildirim ve titreşim

- Çalışma ve mola bitişinde yerel bildirim (alarm açıksa).
- Titreşim ayrı anahtar.
- Android: `POST_NOTIFICATIONS`, `VIBRATE`; bildirim kanalı `pomodoro_timer`.

### Ayarlar

- Çalışma ve mola süreleri (dakika).
- Alarm ve titreşim.
- Tema: sistem / açık / koyu; vurgu rengi seçimi.
- Zamanlayıcıyı sıfırlama kısayolu.

## Alt Navigasyon

| Sekme | İçerik |
|--------|--------|
| Ana sayfa | Pomodoro, ders seçimi, günlük hedef, Focus Tree kartı |
| Plan | Günlük / haftalık / aylık plan |
| İstatistik | Özet kartlar ve grafikler |
| Dersler | Liste, ekle/düzenle/sil |
| Ayarlar | Süreler, bildirim, tema |

`IndexedStack` ile sekme widget’ları duruyor; sekme değişince zamanlayıcı durumu korunur.

## Çalıştırma

```bash
flutter pub get
flutter run
```

```bash
flutter analyze
flutter test
```

## Değişiklik Günlüğü

Projede yapılan güncellemeler tarih bazında `docs/DEGISIKLIK_GUNLUGU.md` dosyasında tutulur. Her anlamlı değişiklikten sonra bu dosyaya kısa bir madde ekleyin.

## Dosya Konumları (Referans)

| Amaç | Dosya |
|------|--------|
| Değişiklik günlüğü | `docs/DEGISIKLIK_GUNLUGU.md` |
| Uygulama girişi | `lib/main.dart` |
| Tema ve `MaterialApp` | `lib/app.dart` |
| Hive başlatma | `lib/core/hive/hive_init.dart` |
| Pomodoro durumu | `lib/features/timer/providers/pomodoro_notifier.dart` |
| Ana ekran | `lib/features/timer/screens/home_screen.dart` |
| Kabuk | `lib/features/shell/main_shell_screen.dart` |

---

*Bu özet, geliştirme sırasında uygulanan mimari ve özellikleri belgelemek için oluşturulmuştur.*
