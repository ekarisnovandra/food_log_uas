# FoodLog 3.0

Aplikasi Flutter untuk mencari produk makanan melalui Open Food Facts dan mencatat konsumsi makanan secara lokal.

## Fitur

- **Beranda**: ringkasan kalori/protein hari ini, progress target harian, tiga catatan terbaru, dan pintasan cepat ke pencatatan serta pengaturan.
- **Catatan**: riwayat berdasarkan tanggal, total kalori/protein per hari, hapus makanan dengan konfirmasi, dan buka detail produk.
- **CATAT**: tombol tengah untuk mencari produk atau menambah makanan manual.
- **Detail produk**: informasi gizi lengkap per 100 g dan per porsi, simulasi porsi terhadap target harian, Nutri-Score, NOVA, alergen, komposisi, dan kategori.
- **Statistik**: visualisasi total kalori 7 hari terakhir, rata-rata harian, dan jumlah hari aktif.
- **Target harian**: preset Defisit/Maintenance/Lean Bulk/Kustom, pengaturan manual kalori & protein dengan slider, pratinjau target, dan kalkulator otomatis berbasis Mifflin-St Jeor.
- **Pengaturan**: filter produk Indonesia, target harian, dan informasi sumber data.
- Nama produk Bahasa Indonesia diprioritaskan bila `product_name_id` tersedia.
- Saat menambah produk, pilih porsi dalam gram (nilai API biasanya per 100 g).
- Penyimpanan lokal menggunakan `shared_preferences`, menggunakan kunci data versi sebelumnya `foodlog_entries_v1`.

## Cara menjalankan

1. Buka **folder utama proyek ini**, bukan subfolder `android`, di Android Studio.
2. Jalankan `flutter pub get`.
3. Jalankan `flutter analyze`, `flutter test`, kemudian `flutter run`.
4. Saat merilis aplikasi atau menggunakan API secara nyata, gunakan alamat kontak valid:

```powershell
flutter run --dart-define=FOODLOG_CONTACT=alamat-email-valid@example.com
```

Ganti `alamat-email-valid@example.com` dengan email aktif pengelola aplikasi. Ini digunakan pada header `User-Agent` untuk memenuhi pedoman Open Food Facts.

## API dan batasan data

- Pencarian teks bebas: `https://world.openfoodfacts.org/cgi/search.pl` (legacy v1, karena v2 tidak mendukung keyword search).
- Detail produk: `https://world.openfoodfacts.org/api/v2/product/{code}.json` (v2) untuk gizi lengkap, Nutri-Score, NOVA, alergen, komposisi, dan kategori.
- Filter Indonesia menambahkan `tagtype_0=countries`, `tag_contains_0=contains`, dan `tag_0=Indonesia` ke permintaan pencarian ke server. Ini filter **negara pemasaran produk**, bukan masakan tradisional.
- `lc=id` serta `Accept-Language: id` dipakai untuk konteks Indonesia dan `product_name_id` didahulukan.
- Pencarian dilakukan hanya ketika pengguna menekan Cari, bukan pada setiap ketikan, untuk menghormati batas API (10 permintaan pencarian per menit per IP). Jika filter Indonesia diubah saat hasil sudah tampil, pencarian dijalankan ulang otomatis.
- Produk tanpa data gizi mungkin muncul dengan nilai kosong dan ditandai `—`; total yang ditampilkan hanya estimasi parsial.
- Input masakan rumahan tersedia secara manual; tidak ada nilai gizi yang dibuat-buat.
- Informasi produk bersumber dari **Open Food Facts** (ODbL). Periksa kewajiban atribusi dan share-alike bila mendistribusikan ulang data.

## Struktur proyek

```text
lib/
  main.dart                      # Aplikasi, bottom navigation, dan lazy tab
  models/
    food_product.dart            # Data produk dan entri catatan
    food_product_detail.dart     # Detail produk dari API v2
    daily_goals.dart             # Target harian, preset, kalkulator
  services/
    food_api_service.dart        # Pencarian v1 dan detail v2
    food_storage.dart            # Penyimpanan lokal dan migrasi
  screens/
    home_screen.dart             # Ringkasan hari ini
    log_screen.dart              # Riwayat per tanggal
    search_screen.dart           # Pencarian produk dan input manual
    product_detail_screen.dart   # Detail produk dan simulasi porsi
    stats_screen.dart            # Statistik 7 hari
    goal_settings_screen.dart    # Target harian dan kalkulator
    settings_screen.dart         # Preferensi dan info data
  theme/
    app_theme.dart               # Warna, tipografi, dan tema Material 3
  utils/
    food_helpers.dart            # Helper tanggal, total, dan format angka
  widgets/
    common_widgets.dart          # PageHeader, AppCard, FoodCard, EmptyState
    food_entry_dialogs.dart      # Bottom sheet porsi dan dialog manual
```

## Catatan instalasi Android

`android/app/build.gradle.kts` memakai Android NDK `27.0.12077973`. Bila ADB mengembalikan `INSTALL_FAILED_USER_RESTRICTED`, izinkan instalasi via USB pada opsi developer HP dan setujui dialog instalasi. Build APK berhasil **tidak berarti** APK sudah berhasil diinstal.
