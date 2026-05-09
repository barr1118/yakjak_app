# Product Requirements Document (PRD) - YakJak

## 1. Pendahuluan
**Nama Produk:** YakJak (YAKJAK.ID)
**Platform:** Mobile Application (Android & iOS)
**Framework Utama:** Flutter
**Tujuan Produk:** 
YakJak adalah aplikasi mobile yang dirancang khusus untuk para penggiat alam bebas (pendaki gunung, *trekker*, dan petualang). Aplikasi ini berfungsi sebagai platform kurasi untuk menemukan destinasi alam tersembunyi (*hidden gems*), lengkap dengan informasi rute, tingkat kesulitan, estimasi waktu tempuh, serta peta navigasi rute (*polyline*).

## 2. Target Pengguna
- **Pendaki dan Trekker:** Individu yang mencari rute pendakian atau jalur *trekking* baru dengan informasi detail terkait jarak dan elevasi.
- **Pecinta Alam Bebas:** Orang yang suka menjelajahi alam (pantai tersembunyi, air terjun, pegunungan).
- **Penjelajah Lokal:** Wisatawan yang mencari rekomendasi tempat *anti-mainstream*.

## 3. Spesifikasi Desain & UI/UX
Aplikasi mengusung bahasa desain **"Tactical Dark Theme"** (Tema Gelap Taktikal) yang memberikan kesan kokoh, premium, dan dekat dengan alam.
- **Warna Utama:**
  - Background (Scaffold): Cokelat Gelap (`#1a1203`)
  - Primary (Aksen Utama): Sage Green (`#bbcca3`)
  - Secondary/Highlight: Orange Taktikal (`#ea580c`)
  - Surface/Cards: Varian Cokelat Gelap (`#271e0c`, `#322915`)
- **Tipografi:** Menggunakan Google Fonts `Lexend` untuk kesan modern, tebal, dan mudah dibaca (legibility tinggi) di luar ruangan.
- **Elemen UI:** *Bento-grid* untuk statistik, *Chips* untuk filter kategori, dan *Card* dengan sudut *rounded* dipadukan dengan *border outline* tipis.

## 4. Fitur & Fungsionalitas Utama

### 4.1. Halaman Beranda (Home Page)
Berfungsi sebagai pusat penemuan (*discovery*) destinasi alam.
- **Header:** Menampilkan Logo YAKJAK.ID dan ikon profil pengguna.
- **Search Bar:** Kolom pencarian destinasi (UI/UX *mockup* siap, fungsi pencarian menyusul).
- **Filter Kategori (Chips):** Filter horizontal untuk Beaches, Mountains, Waterfalls.
- **Featured Hidden Gems (Carousel Horizontal):** 
  - Menampilkan rekomendasi utama dalam bentuk kartu memanjang (lebar 240px).
  - Informasi pada kartu: Gambar penuh (*hero image*), tingkat kesulitan (dilengkapi warna indikator khusus: Merah untuk "Hard", Hijau untuk "Moderate"), rating (bintang), nama tempat, dan deskripsi singkat.
- **Nearby Expeditions (List Vertikal):**
  - Menampilkan daftar destinasi terdekat.
  - Informasi pada kartu: Gambar *thumbnail*, nama tempat, jarak tempuh (km), kategori medan, dan tingkat kesulitan.
- **Bottom Navigation Bar:** Terdiri dari 4 menu utama: EXPLORE (Aktif), MAP, OFFLINE, PROFILE.

### 4.2. Halaman Detail Destinasi (Detail Page)
Berfungsi untuk menyajikan informasi mendalam sebelum pengguna memulai perjalanan.
- **Hero Image (Bagian Atas):** Gambar destinasi layar penuh dengan gradien hitam di bagian bawah. Terdapat *badge* kategori (contoh: FOREST) dan peringatan kesulitan.
- **Tombol Aksi Utama:** Tombol "Download for Offline" yang mencolok (Primary Sage Green) agar pengguna dapat menyimpan data sebelum hilang sinyal di hutan.
- **Statistik Bento Grid:** Tampilan metrik kunci perjalanan yang rapi dan mudah dibaca:
  - Jarak Tempuh (Distance) dalam **km**.
  - Estimasi Waktu (Est. Time) dalam **jam**.
  - Peningkatan Elevasi (Elevation Gain) dalam **meter**.
- **Trail Overview:** Kotak deskripsi naratif yang menjelaskan medan rute.
- **Map Preview (Integrasi Peta):** 
  - Menampilkan peta interaktif yang tertanam (*embedded*) menggunakan OpenStreetMap (OSM).
  - Menampilkan **Titik Marker** (Ikon Orange) pada lokasi tujuan akhir.
  - Menampilkan **Garis Rute (Polyline)** berwarna Sage Green yang membentang di atas peta berdasarkan kumpulan koordinat (Latitude/Longitude).

## 5. Arsitektur Teknis & Data
- **Manajemen State / Navigasi:** Menggunakan `StatefulWidget` dasar dan standar `Navigator.push/pop` Flutter.
- **Sumber Data saat ini:** *Mock Data* lokal (`mock_data.dart`) yang berisi *List* of `Place`.
- **Model Data (`Place`):**
  - `name` (String)
  - `image` (String - path aset lokal)
  - `description` (String)
  - `lat`, `lng` (Double - Koordinat Utama)
  - `track` (List<List<double>> - Kumpulan titik koordinat untuk menggambar Polyline rute)
  - `difficulty`, `category`, `estTime` (String)
  - `distance`, `elevationGain` (Double/Int)
- **Dependensi Pihak Ketiga (pubspec.yaml):**
  - `flutter_map`: Untuk mesin render peta (menggantikan Google Maps untuk efisiensi dan kustomisasi *tile*).
  - `latlong2`: Utilitas matematika perhitungan koordinat peta.
  - `google_fonts`: Manajemen tipografi otomatis (Lexend).

## 6. Rencana Pengembangan Selanjutnya (Roadmap)
Beberapa fitur yang saat ini berstatus "Coming Soon" dalam UI dan perlu direalisasikan di tahap *sprint* berikutnya:
1. **Navigasi Tab 'MAP':** Tampilan peta layar penuh (*fullscreen*) yang menampilkan semua titik rute dari seluruh destinasi secara bersamaan.
2. **Fitur 'OFFLINE' (Download):** Kemampuan untuk mengunduh *Tile* Peta dan data rute ke penyimpanan lokal (*local storage/SQLite*) menggunakan tombol "Download for Offline".
3. **Tab 'PROFILE':** Halaman akun pengguna untuk melihat riwayat pendakian yang sudah diselesaikan.
4. **Fungsi Search & Filter Aktual:** Menghubungkan UI kolom pencarian dan *chip filter* dengan logika penyaringan data pada `mockPlaces`.
5. **Integrasi Backend:** Memigrasikan *Mock Data* ke layanan *Backend* sesungguhnya (seperti Firebase Firestore atau Supabase) untuk memuat destinasi secara dinamis.

---
*Dokumen ini dibuat secara dinamis berdasarkan kode sumber YAKJAK.ID saat ini.*
