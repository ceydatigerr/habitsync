# HabitSync - Veritabanı Yapısı ve Kurulum

## ✅ Tamamlanan İşlemler

### 1. **Veritabanı Sistemi: Hive NoSQL**

- Hafif, hızlı ve Flutter ile mükemmel uyumlu yerel veritabanı
- Key-value store yapısı
- TypeAdapter ile tip güvenliği sağlandı

### 2. **Veritabanı Mimarisi**

#### Oluşturulan Dosyalar:

- `lib/database_helper.dart` - Merkezi veritabanı yönetimi
- `lib/models.dart` - Hive adaptörleri ile güncellenmiş modeller
- `lib/models.g.dart` - Otomatik oluşturulan TypeAdapter'lar

#### Veritabanı Boxları:

1. **habitsBox** - Alışkanlık verileri
2. **userBox** - Kullanıcı profil bilgileri (ad, email, şifre)
3. **settingsBox** - Uygulama ayarları (tema modu)

### 3. **Model Yapısı**

#### Habit Model

```dart
@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String name;
  @HiveField(2) final String emoji;
  @HiveField(3) final String color;
  @HiveField(4) final double goalValue;
  @HiveField(5) final HabitUnit unit;
  @HiveField(6) final List<String> days;
  @HiveField(7) Map<String, double> history;
}
```

#### HabitUnit Enum

```dart
@HiveType(typeId: 1)
enum HabitUnit {
  liters, amount, minutes, pages,
  kilometers, hours, calorie
}
```

### 4. **DatabaseHelper API**

#### Habit İşlemleri:

- `saveHabits(List<Habit>)` - Alışkanlıkları kaydet
- `loadHabits()` - Alışkanlıkları yükle
- `clearHabits()` - Tüm alışkanlıkları sil

#### Kullanıcı İşlemleri:

- `saveUser(name, email, password)` - Kullanıcı bilgilerini kaydet
- `loadUser()` - Kullanıcı bilgilerini yükle

#### Ayar İşlemleri:

- `saveThemeMode(bool)` - Tema modunu kaydet
- `loadThemeMode()` - Tema modunu yükle

### 5. **Güncellenmiş Controller**

`HabitController` artık:

- Uygulama açılışında veritabanından veri yükler
- Kullanıcı bilgileri kalıcı olarak saklanır
- Tema tercihi hatırlanır
- Tüm habit değişiklikleri otomatik kaydedilir

### 6. **Performans İyileştirmeleri**

✅ TypeAdapter kullanımı → Daha hızlı serialization
✅ Merkezi veritabanı yönetimi → Kolay bakım
✅ Otomatik kaydetme → Veri kaybı riski yok
✅ Async işlemler → UI donması yok

## 🚀 Kullanım

### İlk Kurulum Yapıldı:

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Uygulamayı Çalıştırma:

```bash
flutter run
```

## 📊 Veritabanı Özellikleri

- **Otomatik Başlatma**: main.dart içinde `DatabaseHelper.init()`
- **Kalıcı Veri**: Uygulama kapatılsa bile veriler korunur
- **Tip Güvenliği**: Hive TypeAdapter ile compile-time tip kontrolü
- **Platform Desteği**: Android, iOS, Web, Desktop - hepsinde çalışır

## 🔧 Veritabanı Konumu

- **Android**: `/data/data/<package_name>/files`
- **iOS**: `<App Documents>/`
- **macOS/Linux/Windows**: Application support dizini
- **Web**: IndexedDB

## ✨ Yeni Özellikler

1. **Kullanıcı Profili Kalıcılığı**

   - Ad, email, şifre artık kaydediliyor
   - Uygulama yeniden açıldığında hatırlanıyor

2. **Tema Tercihi Kalıcılığı**

   - Karanlık/Aydınlık tema tercihi kaydediliyor

3. **Otomatik Veri Yedekleme**
   - Her değişiklik anında kaydediliyor
   - Veri kaybı riski minimize edildi

## 📝 Gelecek Geliştirmeler (Opsiyonel)

- Export/Import özelliği (JSON)
- Cloud backup (Firebase)
- Veri şifreleme
- Çoklu kullanıcı desteği

## ⚠️ Notlar

- `models.g.dart` dosyası otomatik oluşturulur, manuel düzenlemeyin
- Modellerde değişiklik yapıldığında `build_runner` tekrar çalıştırılmalı
- Veritabanı migration gerekirse `DatabaseHelper` üzerinden yönetilebilir
