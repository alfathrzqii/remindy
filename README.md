# Remindy

Remindy adalah aplikasi manajemen tugas (Task Management) berbasis mobile yang dirancang untuk membantu pelajar dan mahasiswa mengelola tenggat waktu akademik dengan arsitektur Offline-First.

## Screenshots
| Home | Add Task | Stats |
| ---- | -------- | ----- |
|![home](screenshots/home.png)|![add task](screenshots/add_task.png)|![stats](screenshots/stats.png)|

## Fitur Utama
1. Manajemen Tugas (CRUD): Tambah, Edit, Hapus (Swipe-to-delete), dan Tandai Selesai dengan pengelompokan otomatis (*Terlewat*, *Hari Ini*, *Mendatang*, *Selesai*).
2. Smart Notifications: Pengingat lokal otomatis saat Deadline, H-1 Jam, dan H-1 Hari tanpa koneksi internet.
3. Offline-First & Ringan: Menggunakan SQLite terindeks, state in-memory tanpa reload berulang, serta dependency minimal tanpa library bloat.
4. Productivity Stats: Grafik Donut interaktif berbasis `CustomPainter` ringan, kartu progres bergelombang (*wavy progress*), dan rincian per kategori.
5. Material 3 Expressive: Mengikuti panduan resmi Material 3 Expressive dengan skema warna adaptif (*Light*, *Dark*, *System*), tipografi *Emphasized*, bentuk organik `MaterialShapes`, *Connected Button Group*, *Short Navigation Bar*, dan animasi pegas (`Springs`).

## Tech Stack
- Framework: Flutter (`material_ui`)
- Language: Dart
- Architecture: MVVM (Model-View-ViewModel + `InheritedNotifier`)
- Local Database: SQFlite
- Notifications: Flutter Local Notifications + Timezone (`latest_10y`)
- Charts: Custom M3 Expressive Donut Painter (zero-dependency)

## Getting Started

1. Clone repositori: `git clone https://github.com/alfathrozaqi/remindy.git`
2. Install dependencies: `flutter pub get`
3. Jalankan aplikasi: `flutter run`

## Credits

Dikembangkan oleh IMKA Dev untuk memenuhi tugas mata kuliah Rekayasa Perangkat Lunak.
- [@izzanbcy](https://github.com/izzanbcy) (Project Manager)
- [@BamzzzK](https://github.com/bamzzzk) (System Analyst)
- [@keyie2906-cmd](https://github.com/keyie2906-cmd) (System Designer)
- [@alfathrozaqi](https://github.com/alfathrozaqi) (System Programmer)
