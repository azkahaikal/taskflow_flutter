# TaskFlow Flutter App 📱

Aplikasi mobile Flutter untuk manajemen task yang terhubung ke REST API TaskFlow (backend dari UTS).

---

## 🗂️ Struktur File

```
lib/
├── main.dart                    ← Entry point
├── models/
│   └── task.dart                ← Model Task, User, TaskStats
├── services/
│   ├── auth_service.dart        ← HTTP: login, register, logout
│   └── task_service.dart        ← HTTP: CRUD tasks + stats
├── providers/
│   ├── auth_provider.dart       ← State management auth
│   └── task_provider.dart       ← State management tasks
├── screens/
│   ├── splash_screen.dart       ← Cek login saat app dibuka
│   ├── login_screen.dart        ← Halaman login
│   ├── register_screen.dart     ← Halaman daftar akun
│   ├── home_screen.dart         ← List task + search + filter
│   ├── detail_screen.dart       ← Detail + edit task
│   └── add_task_screen.dart     ← Form tambah task
└── widgets/
    ├── task_card.dart           ← Kartu task di list
    ├── stats_card.dart          ← Card statistik
    └── filter_sheet.dart        ← Bottom sheet filter
```

---

## ⚙️ Setup Langkah Demi Langkah

### 1. Pastikan Backend Berjalan

```bash
# Di folder backend kamu:
cd backend

# Edit .env sesuai MySQL kamu:
# DB_USER=root
# DB_PASSWORD=password_mysql_kamu

# Jalankan server:
node src/server.js
# Server akan berjalan di http://localhost:5000
```

### 2. Buat Project Flutter Baru

```bash
flutter create taskflow_app
cd taskflow_app
```

### 3. Salin Semua File

Salin semua file dari folder ini ke project Flutter kamu:
- Timpa `pubspec.yaml`
- Timpa semua file di `lib/`

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Setup AndroidManifest

Buka `android/app/src/main/AndroidManifest.xml` dan pastikan ada:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Dan di tag `<application>` tambahkan:
```xml
android:usesCleartextTraffic="true"
```

### 6. Sesuaikan Base URL

Jika menggunakan:
- **Android Emulator** → sudah benar (`10.0.2.2:5000`)
- **HP Fisik** → ganti di `lib/services/auth_service.dart` dan `task_service.dart`:

```dart
// Cari IP laptop dengan ipconfig (Windows) atau ifconfig (Mac/Linux)
static const String baseUrl = 'http://192.168.1.xxx:5000/api';
```

### 7. Jalankan Aplikasi

```bash
# Pastikan emulator/device sudah aktif
flutter run
```

---

## ✅ Fitur yang Tersedia

| Fitur | Keterangan |
|-------|-----------|
| Splash Screen | Cek token login otomatis |
| Login | Dengan username/email + password |
| Register | Daftar akun baru |
| Logout | Clear token + invalidate di server |
| Tampilkan Task | Three-state: loading, error, data |
| Tambah Task | Form dengan status, priority, due date |
| Edit Task | Edit judul, desc, status, priority |
| Hapus Task | Swipe kiri atau dari detail |
| Ganti Status Cepat | Tap badge status di kartu |
| Filter Task | By status dan/atau priority |
| Pencarian Task | Real-time search by judul/deskripsi |
| Pull to Refresh | Tarik ke bawah untuk refresh |
| Statistik | Progress bar + count per status |

---

## 🌐 Endpoint API yang Digunakan

| Method | Endpoint | Fungsi |
|--------|----------|--------|
| POST | `/api/auth/login` | Login |
| POST | `/api/auth/register` | Daftar |
| POST | `/api/auth/logout` | Logout |
| GET | `/api/auth/me` | Data user |
| GET | `/api/tasks` | Semua task (+ filter) |
| GET | `/api/tasks/:id` | Detail task |
| POST | `/api/tasks` | Buat task |
| PUT | `/api/tasks/:id` | Update task |
| DELETE | `/api/tasks/:id` | Hapus task |
| GET | `/api/tasks/stats` | Statistik |

---

## 🐛 Troubleshooting

**"Tidak bisa terhubung ke server"**
- Pastikan backend sudah jalan (`node src/server.js`)
- Pastikan MySQL sudah aktif
- Cek Base URL di services (10.0.2.2 untuk emulator)
- Cek `android:usesCleartextTraffic="true"` di AndroidManifest

**"Login gagal / Invalid credentials"**
- Pastikan sudah register akun dulu
- Cek username/email dan password

**"Database error"**
- Pastikan MySQL berjalan
- Cek `.env` di backend: DB_USER dan DB_PASSWORD sesuai MySQL lokal
