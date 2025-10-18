# 🐟 Smart Fish Feeder - Panduan Lengkap

## 📱 Aplikasi Flutter untuk Monitoring dan Kontrol Fish Feeder

Aplikasi ini terintegrasi dengan ESP32 untuk monitoring sensor TDS & Suhu serta mengontrol pemberian makan ikan secara otomatis.

---

## ✨ Fitur Utama

### 1. **Dashboard Monitoring**
- 📊 Real-time monitoring TDS (Total Dissolved Solids) dalam ppm
- 🌡️ Real-time monitoring Suhu air dalam °C
- 🎨 Indikator warna status (Hijau = Normal, Kuning = Warning, Merah = Bahaya)
- 📡 Status koneksi WiFi & MQTT
- 🔵 Tombol pemberian makan manual

### 2. **Jadwal Otomatis**
- ⏰ Penjadwalan pemberian makan otomatis
- 📅 Pilih hari aktif (Senin - Minggu)
- 🕐 Atur waktu pemberian makan (jam & menit)
- ✅ Enable/Disable jadwal dengan toggle
- ➕ Tambah jadwal unlimited
- ✏️ Edit dan hapus jadwal
- 💾 Penyimpanan lokal (tidak hilang saat app ditutup)

### 3. **Kalibrasi Sensor**
- 🔬 Kalibrasi sensor TDS dengan larutan standar
- 🌡️ Kalibrasi sensor suhu dengan termometer referensi
- 💾 Kalibrasi tersimpan di ESP32 (flash memory)
- 📝 Status kalibrasi real-time

### 4. **Notifikasi**
- 🔔 Notifikasi saat pemberian makan otomatis
- 📢 Notifikasi status sistem

---

## 🚀 Instalasi

### Prasyarat
- Flutter SDK (versi 3.9.2 atau lebih baru)
- Android Studio / VS Code
- Device Android (API Level 21+) atau Emulator
- ESP32 dengan kode Arduino yang sudah di-upload

### Langkah Instalasi

1. **Clone atau buka project**
   ```bash
   cd smartfeeder
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Konfigurasi MQTT (opsional)**
   
   Jika ingin menggunakan broker MQTT sendiri, edit file:
   `lib/services/mqtt_service.dart`
   
   ```dart
   String _broker = 'broker.hivemq.com'; // Ganti dengan broker Anda
   int _port = 1883;
   ```

4. **Build dan Run**
   
   **Untuk Android:**
   ```bash
   flutter run
   ```
   
   **Atau pilih device:**
   ```bash
   flutter devices
   flutter run -d <device-id>
   ```

---

## 📡 Konfigurasi ESP32

### MQTT Topics yang Digunakan

| Topic | Fungsi | Arah |
|-------|--------|------|
| `fishfeeder/feed` | Perintah pemberian makan | App → ESP32 |
| `fishfeeder/status` | Status sistem | ESP32 → App |
| `fishfeeder/tds` | Data TDS (ppm) | ESP32 → App |
| `fishfeeder/temperature` | Data Suhu (°C) | ESP32 → App |
| `fishfeeder/calibrate/tds` | Kalibrasi TDS | App → ESP32 |
| `fishfeeder/calibrate/temp` | Kalibrasi Suhu | App → ESP32 |
| `fishfeeder/calibrate/status` | Status kalibrasi | ESP32 → App |

### Koneksi WiFi ESP32

Pastikan ESP32 sudah terhubung ke WiFi yang sama dengan smartphone Anda, atau gunakan broker MQTT publik seperti `broker.hivemq.com`.

---

## 📖 Cara Menggunakan

### 1. **Menghubungkan ke ESP32**

1. Upload kode Arduino ke ESP32
2. Buka Serial Monitor untuk melihat IP dan status koneksi
3. Jalankan aplikasi Flutter
4. Aplikasi akan otomatis connect ke broker MQTT
5. Data sensor akan mulai muncul di dashboard

### 2. **Memberi Makan Manual**

1. Buka aplikasi
2. Tekan tombol **"BERI MAKAN SEKARANG"**
3. Servo akan bergerak membuka feeder selama 2 detik
4. Notifikasi muncul bahwa perintah terkirim

### 3. **Mengatur Jadwal Otomatis**

#### Menambah Jadwal Baru:
1. Tap menu **"Lihat Semua"** di bagian jadwal
2. Tekan tombol **+ (floating button)**
3. Isi:
   - **Nama Jadwal**: Contoh "Pagi", "Siang", "Malam"
   - **Waktu**: Pilih jam dan menit
   - **Hari Aktif**: Pilih hari (bisa multiple)
4. Tekan **"Tambah"**

#### Mengedit Jadwal:
1. Tap icon **⋮** di jadwal yang ingin diedit
2. Pilih **"Edit"**
3. Ubah pengaturan
4. Tekan **"Simpan"**

#### Menghapus Jadwal:
1. Tap icon **⋮** di jadwal yang ingin dihapus
2. Pilih **"Hapus"**
3. Konfirmasi penghapusan

#### Enable/Disable Jadwal:
- Toggle switch di sebelah kanan setiap jadwal

### 4. **Kalibrasi Sensor**

#### Kalibrasi TDS:
1. Siapkan larutan kalibrasi standar (contoh: 1413 ppm)
2. Celupkan sensor TDS ke dalam larutan
3. Tunggu pembacaan stabil (±30 detik)
4. Buka menu **Settings** (icon gear)
5. Di bagian **Kalibrasi TDS**, masukkan nilai standar (contoh: 1413)
6. Tekan **"Kalibrasi TDS"**
7. ESP32 akan menghitung faktor kalibrasi dan menyimpannya
8. Status kalibrasi muncul di bawah

#### Kalibrasi Suhu:
1. Siapkan termometer referensi yang akurat
2. Ukur suhu air dengan termometer referensi
3. Tunggu sensor DS18B20 membaca (cek di dashboard)
4. Buka menu **Settings**
5. Di bagian **Kalibrasi Suhu**, masukkan suhu aktual dari termometer
6. Tekan **"Kalibrasi Suhu"**
7. ESP32 akan menghitung offset dan menyimpannya

---

## 🎨 Antarmuka Aplikasi

### Home Screen
```
┌─────────────────────────────────┐
│  Smart Fish Feeder    [WiFi][⚙️] │
├─────────────────────────────────┤
│  ┌─────────────────────────┐    │
│  │     Data Sensor         │    │
│  │  TDS        │   Suhu    │    │
│  │  150 ppm    │   26.5°C  │    │
│  │  Normal     │   Optimal │    │
│  └─────────────────────────┘    │
│                                  │
│  ┌─────────────────────────┐    │
│  │ 🍽️ BERI MAKAN SEKARANG  │    │
│  └─────────────────────────┘    │
│                                  │
│  Jadwal Pemberian Makan         │
│  ⏰ Pagi    07:00  Setiap Hari   │
│  ⏰ Siang   12:00  Setiap Hari   │
│  ⏰ Sore    17:00  Setiap Hari   │
│                    [Lihat Semua] │
│                                  │
│  Status Sistem                   │
│  Menunggu data...                │
└─────────────────────────────────┘
```

### Schedule Screen
```
┌─────────────────────────────────┐
│  ← Jadwal Pemberian Makan       │
├─────────────────────────────────┤
│  ┌─────────────────────────┐    │
│  │ ⏰ Pagi                  │    │
│  │ Waktu: 07:00            │    │
│  │ Setiap Hari       [ON]  │ ⋮  │
│  └─────────────────────────┘    │
│                                  │
│  ┌─────────────────────────┐    │
│  │ ⏰ Siang                 │    │
│  │ Waktu: 12:00            │    │
│  │ Setiap Hari       [ON]  │ ⋮  │
│  └─────────────────────────┘    │
│                                  │
│  ┌─────────────────────────┐    │
│  │ ⏰ Sore                  │    │
│  │ Waktu: 17:00            │    │
│  │ Setiap Hari       [ON]  │ ⋮  │
│  └─────────────────────────┘    │
│                            [+]   │
└─────────────────────────────────┘
```

---

## 🔧 Troubleshooting

### Aplikasi tidak connect ke MQTT

**Solusi:**
1. Pastikan smartphone terhubung ke internet
2. Cek apakah ESP32 sudah online (cek Serial Monitor)
3. Pastikan broker MQTT sama di app dan ESP32
4. Buka menu Kalibrasi → tekan **"Hubungkan Ulang"**

### Sensor tidak menampilkan data

**Solusi:**
1. Cek koneksi MQTT (indikator di header)
2. Restart ESP32
3. Cek wiring sensor di ESP32
4. Lihat Serial Monitor ESP32 untuk error

### Jadwal tidak otomatis berjalan

**Solusi:**
1. Pastikan jadwal dalam status **ON** (toggle aktif)
2. Cek hari aktif sudah dipilih dengan benar
3. Pastikan waktu di smartphone sudah benar
4. Aplikasi harus berjalan di background
5. Pastikan ESP32 terhubung ke MQTT

### Kalibrasi gagal

**Solusi:**
1. Pastikan koneksi MQTT aktif
2. Tunggu pembacaan sensor stabil
3. Gunakan larutan kalibrasi yang sesuai
4. Cek Serial Monitor ESP32 untuk detail error

---

## 🛡️ Permissions Android

Aplikasi memerlukan permission berikut:

- ✅ **INTERNET** - Untuk koneksi MQTT
- ✅ **ACCESS_NETWORK_STATE** - Cek status jaringan
- ✅ **POST_NOTIFICATIONS** - Notifikasi (Android 13+)
- ✅ **VIBRATE** - Getar saat notifikasi
- ✅ **WAKE_LOCK** - Background service

Semua permission sudah dikonfigurasi di `AndroidManifest.xml`.

---

## 📊 Status Kualitas Air

### TDS (Total Dissolved Solids)

| Nilai (ppm) | Status | Warna | Deskripsi |
|------------|--------|-------|-----------|
| < 150 | Sangat Rendah | 🔴 Merah | Air terlalu bersih |
| 150-300 | Rendah | 🟠 Orange | Perlu perhatian |
| 300-500 | Normal | 🟢 Hijau | Optimal |
| 500-800 | Tinggi | 🟠 Orange | Kurang baik |
| > 800 | Sangat Tinggi | 🔴 Merah | Bahaya |

### Suhu (Temperature)

| Nilai (°C) | Status | Warna | Deskripsi |
|-----------|--------|-------|-----------|
| < 20 | Terlalu Dingin | 🔵 Biru | Terlalu dingin |
| 20-24 | Dingin | 💠 Light Blue | Kurang hangat |
| 24-28 | Optimal | 🟢 Hijau | Suhu ideal |
| 28-32 | Hangat | 🟠 Orange | Terlalu hangat |
| > 32 | Terlalu Panas | 🔴 Merah | Bahaya |

---

## 📦 Dependencies

```yaml
dependencies:
  mqtt_client: ^10.2.1         # MQTT client
  shared_preferences: ^2.2.2   # Local storage
  provider: ^6.1.1             # State management
  intl: ^0.19.0                # Date/time formatting
  flutter_local_notifications: ^17.0.0  # Notifications
  fl_chart: ^0.68.0            # Charts (untuk fitur masa depan)
```

---

## 📁 Struktur Project

```
lib/
├── models/
│   ├── sensor_data.dart          # Model data sensor
│   └── feeding_schedule.dart     # Model jadwal
├── providers/
│   ├── sensor_provider.dart      # Provider sensor data
│   └── schedule_provider.dart    # Provider jadwal
├── screens/
│   ├── home_screen.dart          # Layar utama
│   ├── schedule_screen.dart      # Layar jadwal
│   └── calibration_screen.dart   # Layar kalibrasi
├── services/
│   ├── mqtt_service.dart         # Service MQTT
│   └── notification_service.dart # Service notifikasi
└── main.dart                     # Entry point
```

---

## 🔮 Fitur Masa Depan

- [ ] 📈 Grafik history sensor data
- [ ] 📸 Kamera monitoring (ESP32-CAM)
- [ ] 🌐 Multi-device support
- [ ] 📧 Email notification
- [ ] 🎯 AI feeding recommendation
- [ ] 📱 Widget untuk home screen
- [ ] 🌙 Dark mode
- [ ] 🌍 Multi-language support

---

## 👨‍💻 Developer

Aplikasi ini dibuat untuk sistem Smart Fish Feeder dengan ESP32.

**Hardware:**
- ESP32 DevKit
- TDS Sensor (Analog)
- DS18B20 Temperature Sensor
- OLED Display SSD1306
- Servo Motor
- WiFi Connection

**Software:**
- Flutter 3.9.2+
- Arduino IDE
- MQTT Broker

---

## 📝 Catatan Penting

1. **Jaga smartphone tetap terhubung ke internet** untuk monitoring real-time
2. **Aplikasi harus berjalan** (minimal di background) agar jadwal otomatis berfungsi
3. **Kalibrasi sensor** secara berkala untuk akurasi maksimal
4. **Backup jadwal** tidak perlu dilakukan, otomatis tersimpan lokal
5. **ESP32 harus online** agar semua fitur berfungsi

---

## ❓ FAQ

**Q: Apakah aplikasi harus selalu terbuka?**
A: Tidak, aplikasi bisa berjalan di background. Namun untuk jadwal otomatis, pastikan aplikasi tidak di-force close.

**Q: Berapa banyak jadwal yang bisa dibuat?**
A: Unlimited! Anda bisa membuat jadwal sebanyak yang diperlukan.

**Q: Apakah data sensor tersimpan?**
A: Saat ini aplikasi menyimpan 50 data terakhir di memory. Untuk penyimpanan permanen, fitur ini akan ditambahkan.

**Q: Bagaimana jika koneksi internet terputus?**
A: ESP32 akan tetap menjalankan jadwal yang sudah diprogram. Namun kontrol dari app tidak akan berfungsi.

**Q: Apakah bisa menggunakan broker MQTT pribadi?**
A: Ya! Edit `mqtt_service.dart` dan ganti broker sesuai kebutuhan.

---

## 📞 Support

Jika ada pertanyaan atau masalah, silakan check:
1. Serial Monitor ESP32 untuk debug hardware
2. Console Flutter untuk debug aplikasi
3. Status koneksi di header aplikasi

---

**Selamat menggunakan Smart Fish Feeder! 🐟🎉**
