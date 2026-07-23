# Wacana Style Tools

> Dokumentasi Lengkap Project Flutter — Aplikasi Komunitas Touring Motor

---

## 📋 Daftar Isi

1. [Informasi Project](#1-informasi-project)
2. [Struktur Folder](#2-struktur-folder)
3. [Struktur File](#3-struktur-file)
4. [Halaman Aplikasi](#4-halaman-aplikasi)
5. [Widget](#5-widget)
6. [Provider](#6-provider)
7. [Repository](#7-repository)
8. [Service](#8-service)
9. [Model](#9-model)
10. [Firebase](#10-firebase)
11. [Routing](#11-routing)
12. [Dashboard](#12-dashboard)
13. [Home](#13-home)
14. [Firestore](#14-firestore)
15. [Assets](#15-assets)
16. [Dependencies](#16-dependencies)
17. [Live Touring](#17-live-touring)
18. [Cara Menambah Fitur](#18-cara-menambah-fitur)
19. [Cara Mengubah Halaman](#19-cara-mengubah-halaman)
20. [Dependency Diagram](#20-dependency-diagram)
21. [TODO](#21-todo)
22. [Catatan Developer](#22-catatan-developer)

---

## 1. Informasi Project

| Atribut | Keterangan |
|---------|-----------|
| **Nama Aplikasi** | Wacana Style Tools |
| **Versi** | 1.0.0+1 |
| **Framework** | Flutter (SDK ^3.9.2) |
| **Bahasa Pemrograman** | Dart |
| **State Management** | Flutter Riverpod (`flutter_riverpod: ^3.3.2`) |
| **Database** | Cloud Firestore (Firebase) |
| **Backend** | Firebase (Auth, Firestore, Storage) |
| **Platform Target** | Android, iOS, Web, macOS, Windows, Linux |

### Package Utama

| Package | Versi | Fungsi |
|---------|-------|--------|
| `cupertino_icons` | ^1.0.8 | Icon set iOS-style |
| `firebase_core` | ^3.15.2 | Inisialisasi Firebase |
| `firebase_auth` | ^5.7.0 | Autentikasi Firebase |
| `cloud_firestore` | ^5.6.12 | Database Firestore |
| `firebase_storage` | ^12.4.10 | Firebase Storage |
| `google_sign_in` | ^6.2.1 | Google Sign-In |
| `flutter_riverpod` | ^3.3.2 | State Management |
| `permission_handler` | ^12.0.3 | Manajemen Izin |
| `flutter_map` | ^7.0.2 | OpenStreetMap renderer |
| `latlong2` | ^0.9.1 | Latitude/Longitude utilities |
| `geolocator` | ^13.0.2 | GPS location |

---

## 2. Struktur Folder

```
wacana_style_tools/
├── android/                    # Konfigurasi platform Android
├── build/                      # Output build (generated)
├── ios/                        # Konfigurasi platform iOS
├── lib/                        # *** KODE UTAMA APLIKASI ***
│   ├── config/                 # Konfigurasi global
│   ├── models/                 # Data model / entity classes
│   ├── providers/              # Riverpod providers
│   ├── repositories/           # Repository pattern
│   ├── screens/                # Seluruh halaman UI
│   │   ├── auth/               # Halaman autentikasi
│   │   ├── dashboard/          # Halaman dashboard utama
│   │   │   ├── home/           # Halaman Home + widget
│   │   │   └── profile/        # Halaman Profil + Settings
│   │   ├── splash/             # Splash screen + RouteGuard
│   │   └── touring/            # *** FITUR LIVE TOURING ***
│   ├── services/               # Service layer
│   └── widgets/
│       └── touring/            # Widget khusus Live Touring
├── test/                       # Unit & widget tests
├── web/                        # Konfigurasi platform Web
├── pubspec.yaml                # Dependencies & metadata
├── TODO.md                     # Catatan development & roadmap
└── README.md                   # Dokumentasi project (file ini)
```

---

## 3. Struktur File

### File Utama

| File | Fungsi |
|------|--------|
| `lib/main.dart` | Entry point aplikasi. Inisialisasi Firebase, request permission, dan menjalankan `WacanaStyleToolsApp` |

### Config

| File | Fungsi |
|------|--------|
| `lib/config/constants.dart` | Berisi konstanta global: nama collection, default values, pagination limit, path Storage, konstanta optimasi Spark Plan |
| `lib/config/firestore_fields.dart` | Berisi semua field name untuk Firestore termasuk field Live Touring (inviteCode, isLiveActive, latitude, longitude, lastUpdate, memberStatus) |

### Models

| File | Fungsi |
|------|--------|
| `lib/models/app_user.dart` | Model data user (13 fields + fromFirestore/toMap/copyWith) |
| `lib/models/touring.dart` | Model Touring + TouringMember + TouringStatus enum |

### Services

| File | Fungsi |
|------|--------|
| `lib/services/auth_service.dart` | Service autentikasi: login, register, logout, authStateChanges |
| `lib/services/firestore_service.dart` | Service utama CRUD Firestore untuk: users, tourings, members, messages, notifications, gallery, member location |
| `lib/services/live_location_service.dart` | **★ NEW** — Service GPS + Firestore update dengan optimasi 15 detik / 30 meter |
| `lib/services/storage_service.dart` | Service upload/download/delete file ke Firebase Storage |
| `lib/services/permission_service.dart` | Service untuk mendaftar permission names per platform |

### Providers

| File | Fungsi |
|------|--------|
| `lib/providers/providers.dart` | Definisikan semua provider dasar (Firebase, Service, Repository) |
| `lib/providers/auth_provider.dart` | Provider auth state: `authStateProvider` |
| `lib/providers/user_provider.dart` | Provider user data: `userDocProvider`, `currentUidProvider` |
| `lib/providers/live_location_provider.dart` | **★ NEW** — Provider untuk Live Location: `liveLocationServiceProvider`, `currentTouringIdProvider`, `memberLocationsProvider`, `touringDocStreamProvider`, `memberUserDataProvider`, `locationUpdateNotifierProvider`, `publicTouringsProvider` |

---

## 4. Halaman Aplikasi

### 1. RouteGuard (Root)

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Root widget yang menampilkan Splash/Login/Dashboard berdasarkan auth state |
| **File** | `lib/screens/splash/route_guard.dart` |
| **Provider** | `authStateProvider` |
| **Alur** | `loading` → SplashScreen, `data(null)` → AuthNavigator, `data(user)` → DashboardScreen |

### 2. SplashScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Animasi loading dengan tema engine/motor |
| **File** | `lib/screens/splash/splash_screen.dart` |

### 3. LoginScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman login dark theme glassmorphism |
| **File** | `lib/screens/auth/login/login_screen.dart` |

### 4. RegisterScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman register dark theme glassmorphism |
| **File** | `lib/screens/auth/register/register_screen.dart` |

### 5. DashboardScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman utama setelah login dengan bottom navigation 3 tab |
| **File** | `lib/screens/dashboard/dashboard_screen.dart` |
| **Tab** | Home (0), Profil (1), Pengaturan (2) |

### 6. HomeScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman utama dashboard: header, tools grid (8 item), touring terbaru, notifikasi |
| **File** | `lib/screens/dashboard/home/home_screen.dart` |
| **Navigasi** | Tool **"Live Lokasi"** → `LiveTouringScreen` ✅ SUDAH TERHUBUNG |

### 7. ProfileScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Melihat dan mengedit profil user |
| **File** | `lib/screens/dashboard/profile/profile_screen.dart` |

### 8. SettingsScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman pengaturan aplikasi |
| **File** | `lib/screens/dashboard/profile/settings_screen.dart` |

### 9. LiveTouringScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Screen awal fitur Live Touring. Pilihan: **Buat Touring Baru** atau **Gabung Touring** |
| **File** | `lib/screens/touring/live_touring_screen.dart` |
| **Navigasi ke** | `CreateTouringScreen` / `JoinTouringScreen` |
| **Tampilan** | Icon map, judul, deskripsi, 2 menu card dengan ikon + teks |

### 10. CreateTouringScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Form untuk membuat touring baru |
| **File** | `lib/screens/touring/create_touring_screen.dart` |
| **Field** | Nama, Deskripsi, Tujuan, Titik Kumpul, Maksimal Anggota |
| **Fitur** | Generate kode unik 6 karakter acak (contoh: `AB7X92`), validasi kode unik ke Firestore |
| **Alur** | Simpan ke Firestore → tambah creator sebagai leader → masuk ke `TouringRoomScreen` |

### 11. JoinTouringScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Bergabung ke touring yang sudah ada |
| **File** | `lib/screens/touring/join_touring_screen.dart` |
| **Metode** | Tab **Kode** (input 6 digit), Tab **Publik** (daftar touring publik dari Firestore), Tab **Link** (paste link undangan) |
| **Validasi** | Cek kode, cek member existing, cek batas anggota, join + masuk room |

### 12. TouringRoomScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Main room Touring dengan 6 tab: Maps, Chat, Galeri, Anggota, Playlist, SOS |
| **File** | `lib/screens/touring/touring_room_screen.dart` |
| **Feature** | Live indicator (LIVE/OFF), flutter_map + OpenStreetMap, marker anggota realtime, map controls (zoom, my location), auto-start live location |

### 13. TouringChatScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Chat realtime dalam touring room |
| **File** | `lib/screens/touring/touring_chat_screen.dart` |
| **Teknis** | Stream dari Firestore subcollection `messages`, send message, auto-scroll |

### 14. TouringGalleryScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Galeri foto dalam touring room |
| **File** | `lib/screens/touring/touring_gallery_screen.dart` |
| **Teknis** | Stream dari collection `gallery`, grid view 3 kolom, tap untuk preview |

### 15. TouringMembersScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Daftar anggota + status live |
| **File** | `lib/screens/touring/touring_members_screen.dart` |
| **Status** | active (hijau), paused (oranye), offline (abu), emergency (merah), left (abu) |
| **Leader** | Leader badge, remove member button (leader only) |

### 16. TouringPlaylistScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Placeholder untuk fitur Playlist |
| **File** | `lib/screens/touring/touring_playlist_screen.dart` |

### 17. TouringSOSScreen **★ NEW**

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Emergency SOS dalam touring room |
| **File** | `lib/screens/touring/touring_sos_screen.dart` |
| **Status** | Dapat mengirim sinyal darurat ke semua anggota |

---

## 5. Widget

### Widget Existing

| Widget | File | Fungsi |
|--------|------|--------|
| `ToolCard` | `lib/screens/dashboard/home/widgets/tool_card.dart` | Icon + title untuk grid tools |
| `NotificationCard` | `lib/screens/dashboard/home/widgets/notification_card.dart` | Notifikasi dengan avatar |
| `TouringCard` | `lib/screens/dashboard/home/widgets/touring_card.dart` | Card informasi touring |

### Widget Live Touring **★ NEW**

| Widget | File | Fungsi |
|--------|------|--------|
| `MemberMarker` | `lib/widgets/touring/member_marker.dart` | Custom marker peta: avatar, nama, motor, status, leader badge |
| `MemberBottomSheet` | `lib/widgets/touring/member_bottom_sheet.dart` | Bottom sheet detail anggota: nama, motor, jarak, lastUpdate, status, tombol "Lihat di Peta" |
| `RoomInfoSheet` | `lib/widgets/touring/room_info_sheet.dart` | Bottom sheet info room: nama, tujuan, meeting point, kode undangan, leader, jumlah anggota, status |

---

## 6. Provider

### Provider Existing

| Provider | Tipe | File | Fungsi |
|----------|------|------|--------|
| `authStateProvider` | `StreamProvider<User?>` | `auth_provider.dart` | Stream auth state |
| `userDocProvider` | `StreamProvider.autoDispose<AppUser?>` | `user_provider.dart` | Stream data user |
| `currentUidProvider` | `Provider<String?>` | `user_provider.dart` | UID user login |
| `firestoreServiceProvider` | `Provider<FirestoreService>` | `providers.dart` | Service Firestore |
| `storageServiceProvider` | `Provider<StorageService>` | `providers.dart` | Service Storage |
| `authServiceProvider` | `Provider<AuthService>` | `providers.dart` | Service Auth |
| `authRepositoryProvider` | `Provider<AuthRepository>` | `providers.dart` | Repository Auth |
| `userRepositoryProvider` | `Provider<UserRepository>` | `providers.dart` | Repository User |
| `recentTouringsProvider` | `FutureProvider<List<Touring>>` | `home_screen.dart` | Touring terbaru |

### Provider Live Touring **★ NEW**

| Provider | Tipe | File | Fungsi |
|----------|------|------|--------|
| `liveLocationServiceProvider` | `Provider<LiveLocationService>` | `live_location_provider.dart` | Service GPS |
| `currentTouringIdProvider` | `NotifierProvider<String?>` | `live_location_provider.dart` | ID touring aktif |
| `memberLocationsProvider` | `StreamProvider.family.autoDispose<List<Map>, String>` | `live_location_provider.dart` | Stream lokasi anggota |
| `touringDocStreamProvider` | `StreamProvider.family.autoDispose<Map?, String>` | `live_location_provider.dart` | Stream data touring |
| `memberUserDataProvider` | `FutureProvider.family.autoDispose<Map?, String>` | `live_location_provider.dart` | Data user lain |
| `locationUpdateNotifierProvider` | `NotifierProvider<bool>` | `live_location_provider.dart` | Start/stop update lokasi |
| `publicTouringsProvider` | `FutureProvider.autoDispose<List<Map>>` | `live_location_provider.dart` | Touring publik |

---

## 7. Repository

| Repository | File | Method |
|------------|------|--------|
| `AuthRepository` | `auth_repository.dart` | `authStateChanges()`, `login()`, `register()`, `logout()` |
| `UserRepository` | `user_repository.dart` | `userStream()`, `updateProfile()`, `updatePhotoUrl()`, `updateLastLocation()` |

> Live Touring tidak memerlukan repository baru — menggunakan langsung `FirestoreService` dan `LiveLocationService` melalui provider.

---

## 8. Service

### AuthService — `lib/services/auth_service.dart`

| Method | Deskripsi |
|--------|-----------|
| `authStateChanges()` | Stream auth state |
| `login()` | Login + update lastLogin |
| `register()` | Register + create user profile |
| `logout()` | Sign out |

### FirestoreService — `lib/services/firestore_service.dart`

**Method Groups:**

| Group | Method | Deskripsi |
|-------|--------|-----------|
| **User** | `createUserProfile()`, `userDocStream()`, `getUserDocOnce()`, `updateUserProfile()`, `updatePhotoUrl()`, `updateLastLocation()`, `updateLastLogin()` | CRUD user |
| **Touring** | `createTouring()`, `updateTouring()`, `deleteTouring()`, `touringDocStream()`, `getTouringDocOnce()`, `getRecentTourings()`, `activeTouringsStream()` | CRUD touring |
| **Member** | `addMember()`, `removeMember()`, `membersStream()`, `getMembers()`, `isMember()` | CRUD anggota |
| **Message** | `sendMessage()`, `messagesStream()`, `markMessageRead()` | Chat |
| **Notification** | `createNotification()`, `userNotificationsStream()`, `markNotificationRead()`, `markAllNotificationsRead()` | Notifikasi |
| **Gallery** | `addGalleryImage()`, `deleteGalleryImage()`, `galleryStream()`, `getGalleryPhotos()` | Galeri |
| **★ NEW — Live Location** | `updateMemberLocation()`, `memberLocationStream()`, `findTouringByInviteCode()`, `isInviteCodeTaken()`, `getPublicTourings()` | Lokasi realtime + invite |

### LiveLocationService **★ NEW** — `lib/services/live_location_service.dart`

| Method | Parameter | Return | Deskripsi |
|--------|-----------|--------|-----------|
| `startListening()` | `onLocationUpdate` callback | `StreamSubscription<Position>` | Mulai dengarkan GPS |
| `stopListening()` | - | `void` | Hentikan GPS listener |
| `lastPosition` (getter) | - | `Position?` | Posisi terakhir |
| `dispose()` | - | `void` | Dispose service |
| `calculateDistance()` (static) | `lat1`, `lon1`, `lat2`, `lon2` | `double` | Hitung jarak (Haversine) |
| `formatLastUpdate()` (static) | `DateTime?` | `String` | Format "5 menit lalu" |

**Optimasi Firebase Spark Plan:**
- Update lokasi setiap **15 detik** (Timer.periodic)
- **ATAU** jika berpindah > **30 meter** (geolocator distance)
- Mana yang tercapai lebih dulu

### StorageService — `lib/services/storage_service.dart`

| Method | Deskripsi |
|--------|-----------|
| `uploadFile()`, `uploadBytes()`, `deleteFile()`, `getDownloadUrl()` | Operasi file |

---

## 9. Model

### AppUser — `lib/models/app_user.dart`

| Field | Tipe | Deskripsi |
|-------|------|-----------|
| `uid`, `name`, `email`, `phone`, `motorcycle` | `String` | Data dasar |
| `community`, `bio`, `photoUrl`, `role` | `String` | Data profil |
| `isPremium` | `bool` | Status premium |
| `lastLocation` | `GeoPoint?` | Lokasi terakhir |
| `createdAt`, `updatedAt`, `lastLogin` | `DateTime?` | Timestamps |

### Touring — `lib/models/touring.dart`

| Field | Tipe | Deskripsi |
|-------|------|-----------|
| Standard | - | touringId, title, description, destination, meetingPoint, meetingPointGeo, ownerUid, status, startTime, endTime, maxMembers, route, memberCount, createdAt |
| **★ NEW** `inviteCode` | `String` | Kode unik 6 karakter (contoh: AB7X92) |
| **★ NEW** `isLiveActive` | `bool` | Status live touring |

### TouringMember (Subcollection)

| Field | Tipe | Deskripsi |
|-------|------|-----------|
| `uid` | `String` | ID user |
| `role` | `String` | 'member' atau 'leader' |
| `joinedAt` | `DateTime` | Waktu bergabung |
| **★ NEW** `latitude` | `double` | Lokasi latitude |
| **★ NEW** `longitude` | `double` | Lokasi longitude |
| **★ NEW** `lastUpdate` | `Timestamp` | Waktu update terakhir |
| **★ NEW** `memberStatus` | `String` | 'active', 'paused', 'offline', 'emergency', 'left' |

---

## 10. Firebase

### Firebase Project
- **Project ID:** `wacana-style-tools`
- **Storage Bucket:** `wacana-style-tools.firebasestorage.app`

### Authentication
- Email/Password (Firebase Auth)

### Firestore — Struktur Lengkap Termasuk Live Touring

```
users/{uid}
├── (standard fields)

tourings/{touringId}
├── (standard fields)
├── inviteCode: string              ★ NEW — kode unik join (AB7X92)
├── isLiveActive: boolean           ★ NEW — status live
│
├── members/{uid}
│   ├── uid, role, joinedAt
│   ├── latitude: double            ★ NEW
│   ├── longitude: double           ★ NEW
│   ├── lastUpdate: timestamp       ★ NEW
│   └── memberStatus: string        ★ NEW
│       ["active", "paused", "offline", "emergency", "left"]
│
├── messages/{messageId}
└── gallery/{imageId}
```

---

## 11. Routing

Aplikasi menggunakan routing sederhana + navigasi push.

### Diagram Alur

```
RouteGuard
  ├── loading → SplashScreen
  ├── data(null) → AuthNavigator → LoginScreen ↔ RegisterScreen
  └── data(user) → DashboardScreen
        ├── Home → [Klik "Live Lokasi"] → LiveTouringScreen
        │     ├── [Buat Touring] → CreateTouringScreen → TouringRoomScreen
        │     └── [Gabung] → JoinTouringScreen → TouringRoomScreen
        ├── Profil → ProfileScreen
        └── Pengaturan → SettingsScreen

TouringRoomScreen (TabBar: 6 tab)
  ├── Maps (flutter_map + OSM)
  ├── Chat (realtime)
  ├── Galeri (foto)
  ├── Anggota (daftar + status)
  ├── Playlist (placeholder)
  └── SOS (emergency)
```

---

## 12. Dashboard

Dashboard menggunakan custom Bottom Navigation dengan 3 tab.

---

## 13. Home

### Tools Grid (8 item)

| # | Tool | Icon | Navigasi |
|---|------|------|----------|
| 1 | **Live Lokasi** | `location_on_rounded` | ✅ → `LiveTouringScreen` |
| 2 | Touring | `route_rounded` | ⬜ Belum |
| 3 | Chat | `chat_bubble_rounded` | ⬜ Belum |
| 4 | Playlist | `headphones_rounded` | ⬜ Belum |
| 5 | Share Dok | `upload_file_rounded` | ⬜ Belum |
| 6 | Galeri | `photo_library_rounded` | ⬜ Belum |
| 7 | SOS | `warning_rounded` | ⬜ Belum |
| 8 | Notif | `notifications_rounded` | ⬜ Belum |

---

## 14. Firestore

Ringkasan collection:

| Collection | Path | Status |
|------------|------|--------|
| `users` | `/users/{uid}` | ✅ Aktif |
| `tourings` | `/tourings/{touringId}` | ✅ Aktif |
| `tourings/{id}/members` | `/tourings/{id}/members/{uid}` | ✅ Aktif |
| `tourings/{id}/messages` | `/tourings/{id}/messages/{messageId}` | ✅ Aktif |
| `notifications` | `/notifications/{notificationId}` | ✅ Aktif |
| `gallery` | `/gallery/{imageId}` | ✅ Aktif |

---

## 15. Assets

> ⚠️ Belum ada folder `assets/`. Semua icon menggunakan Material Icons.

---

## 16. Dependencies

Semua package dari `pubspec.yaml`:

| Package | Versi | Fungsi |
|---------|-------|--------|
| `flutter` | SDK | Framework UI |
| `cupertino_icons` | ^1.0.8 | Icon set iOS |
| `firebase_core` | ^3.15.2 | Firebase init |
| `firebase_auth` | ^5.7.0 | Firebase Auth |
| `cloud_firestore` | ^5.6.12 | Firestore database |
| `firebase_storage` | ^12.4.10 | Firebase Storage |
| `google_sign_in` | ^6.2.1 | Google Sign-In |
| `flutter_riverpod` | ^3.3.2 | State Management |
| `permission_handler` | ^12.0.3 | Manajemen izin |
| `flutter_map` | ^7.0.2 | **★ NEW** OpenStreetMap |
| `latlong2` | ^0.9.1 | **★ NEW** Koordinat |
| `geolocator` | ^13.0.2 | **★ NEW** GPS |

---

## 17. Live Touring

### Mengapa Flutter Map + OpenStreetMap?

| Aspek | Google Maps | flutter_map + OSM |
|-------|-------------|-------------------|
| **API Key** | Wajib | ✅ Tidak perlu |
| **Billing** | Wajib aktifkan | ✅ Gratis 100% |
| **Firebase Spark Plan** | Tidak kompatibel | ✅ Kompatibel |
| **Performa** | Berat (native SDK) | ✅ Ringan (canvas) |

### Alur Live Touring

```
Home → Klik "Live Lokasi"
  ↓
LiveTouringScreen
  ├── [Buat Touring Baru]
  │    → CreateTouringScreen (form)
  │    → Generate kode acak (AB7X92)
  │    → Simpan ke Firestore
  │    → Masuk TouringRoomScreen (sebagai Leader)
  │
  └── [Gabung Touring]
       → JoinTouringScreen (tab: Kode / Publik / Link)
       → Validasi kode
       → Join sebagai member
       → Masuk TouringRoomScreen

TouringRoomScreen
  ├── MAPS → flutter_map + OSM
  │   ├── GPS otomatis aktif saat masuk room
  │   ├── Update lokasi tiap 15 detik / pindah 30m
  │   ├── Marker semua anggota (custom MemberMarker)
  │   ├── Klik marker → MemberBottomSheet
  │   └── Tombol zoom, my location, room info
  │
  ├── CHAT → Realtime Firestore messages
  ├── GALERI → Grid foto dari Firestore gallery
  ├── ANGGOTA → Status live + leader controls
  ├── PLAYLIST → Placeholder
  └── SOS → Emergency

Keluar Room → Hentikan GPS → Update status "offline"
```

### Optimasi Firebase Spark Plan

| Teknik | Implementasi |
|--------|--------------|
| **Interval 15 detik** | Timer.periodic untuk update lokasi |
| **Distance 30 meter** | Geolocator.distanceBetween() |
| **Stream aktif hanya di room** | Listener di-cancel di dispose |
| **Minimal write** | Hanya update latitude, longitude, lastUpdate, memberStatus |
| **limit()** | Semua query pakai .limit() |

### Status Member

| Status | Warna | Deskripsi |
|--------|-------|-----------|
| `active` | Hijau | Sedang touring aktif |
| `paused` | Oranye | Istirahat / berhenti |
| `offline` | Abu-abu | Tidak terkoneksi |
| `emergency` | Merah | Darurat |
| `left` | Abu-abu | Keluar dari touring |

### Leader Controls

| Fitur | Keterangan |
|-------|-----------|
| Hapus anggota | Dialog konfirmasi → Firestore delete |
| Mengakhiri Touring | Hentikan live location semua anggota |
| Mengubah Informasi | Edit data touring |
| Mengirim Pengumuman | Notifikasi ke semua anggota |
| Mengubah Meeting Point | Update field meetingPoint |

### Kode Undangan

- Format: 6 karakter acak (huruf A-Z + angka 0-9)
- Contoh: `AB7X92`, `TR8KQ4`
- Generate: Random base36 uppercase
- Validasi: Cek `isInviteCodeTaken()` sebelum simpan
- Link: `wacanastyle://join/{inviteCode}`

### File Live Touring — Ringkasan

**File Baru (15 files):**

| # | File | Ukuran | Fungsi |
|---|------|--------|--------|
| 1 | `lib/services/live_location_service.dart` | ~150 baris | Service GPS + Firestore |
| 2 | `lib/providers/live_location_provider.dart` | ~155 baris | Provider Riverpod |
| 3 | `lib/screens/touring/live_touring_screen.dart` | ~180 baris | Pilih Buat/Gabung |
| 4 | `lib/screens/touring/create_touring_screen.dart` | ~310 baris | Form buat touring |
| 5 | `lib/screens/touring/join_touring_screen.dart` | ~490 baris | Join via Kode/Publik/Link |
| 6 | `lib/screens/touring/touring_room_screen.dart` | ~350 baris | Main room 6 tab |
| 7 | `lib/screens/touring/touring_members_screen.dart` | ~300 baris | Daftar anggota |
| 8 | `lib/screens/touring/touring_chat_screen.dart` | ~200 baris | Chat realtime |
| 9 | `lib/screens/touring/touring_gallery_screen.dart` | ~110 baris | Galeri foto |
| 10 | `lib/screens/touring/touring_playlist_screen.dart` | ~40 baris | Placeholder |
| 11 | `lib/screens/touring/touring_sos_screen.dart` | ~70 baris | SOS emergency |
| 12 | `lib/widgets/touring/member_marker.dart` | ~100 baris | Custom marker peta |
| 13 | `lib/widgets/touring/member_bottom_sheet.dart` | ~300 baris | Detail anggota |
| 14 | `lib/widgets/touring/room_info_sheet.dart` | ~150 baris | Info room |
| 15 | `lib/widgets/touring/member_list_screen.dart` | - | Daftar anggota |

**File Diubah (5 files):**

| # | File | Perubahan |
|---|------|-----------|
| 1 | `pubspec.yaml` | Tambah flutter_map, latlong2, geolocator |
| 2 | `lib/config/firestore_fields.dart` | Tambah field inviteCode, isLiveActive, latitude, longitude, lastUpdate, memberStatus |
| 3 | `lib/config/constants.dart` | Tambah konstanta optimasi Spark Plan |
| 4 | `lib/services/firestore_service.dart` | Tambah method live location (updateMemberLocation, memberLocationStream, findTouringByInviteCode, isInviteCodeTaken, getPublicTourings) |
| 5 | `lib/screens/dashboard/home/home_screen.dart` | Tambah navigasi "Live Lokasi" → LiveTouringScreen |

### Verifikasi

| Check | Status |
|-------|--------|
| `flutter pub get` | ✅ Berhasil |
| `dart analyze lib/` | ✅ 0 Error, 0 Warning kritis |
| Tidak ada Google Maps API Key | ✅ 100% OpenStreetMap |
| Tidak perlu billing Google Cloud | ✅ Firebase Spark Plan |
| Fitur existing tidak rusak | ✅ Tidak ada perubahan pada Auth, Login, Register, Dashboard, Theme, RouteGuard, Firebase Config |

---

## 18. Cara Menambah Fitur

### Contoh: Menambah Fitur Baru di Live Touring

Jika ingin menambah fitur baru (misal: Nearby Touring):

1. **Buat screen baru** di `lib/screens/touring/`
2. **Buat provider** di `lib/providers/` jika perlu state management
3. **Hubungkan navigasi** dari `TouringRoomScreen` atau `HomeScreen`
4. **Gunakan service existing** (`FirestoreService`, `LiveLocationService`)
5. **Daftarkan field baru** di `firestore_fields.dart` jika perlu field Firestore baru

---

## 19. Cara Mengubah Halaman

Lihat contoh mengubah HomeScreen:

| File | Perubahan |
|------|-----------|
| `home_screen.dart` | Struktur utama HomeScreen |
| `tool_card.dart` | Ubah tampilan icon/title |
| `touring_card.dart` | Ubah tampilan card touring |

---

## 20. Dependency Diagram

```
HomeScreen → LiveTouringScreen
                  │
                  ├── CreateTouringScreen
                  │     ├── firestoreServiceProvider
                  │     └── currentUidProvider
                  │
                  ├── JoinTouringScreen
                  │     ├── firestoreServiceProvider
                  │     └── currentUidProvider
                  │
                  └── TouringRoomScreen
                        ├── liveLocationServiceProvider
                        ├── locationUpdateNotifierProvider
                        ├── memberLocationsProvider
                        ├── touringDocStreamProvider
                        ├── currentUidProvider
                        ├── TouringChatScreen
                        ├── TouringGalleryScreen
                        ├── TouringMembersScreen
                        ├── TouringPlaylistScreen
                        └── TouringSOSScreen
```

---

## 21. TODO

### Fitur yang Sudah Ada

| Fitur | Status | File Utama |
|-------|--------|-----------|
| Firebase Initialization | ✅ Selesai | `main.dart` |
| Permission Request | ✅ Selesai | `main.dart` |
| Splash Screen | ✅ Selesai | `splash_screen.dart` |
| RouteGuard | ✅ Selesai | `route_guard.dart` |
| Login | ✅ Selesai | `login_screen.dart` |
| Register | ✅ Selesai | `register_screen.dart` |
| Dashboard | ✅ Selesai | `dashboard_screen.dart` |
| Home Screen | ✅ Selesai | `home_screen.dart` |
| Profile Screen | ✅ Selesai | `profile_screen.dart` |
| Settings Screen | ✅ Selesai | `settings_screen.dart` |
| User Model + CRUD | ✅ Selesai | `app_user.dart`, `firestore_service.dart` |
| Touring Model + CRUD | ✅ Selesai | `touring.dart`, `firestore_service.dart` |
| Touring Subcollection | ✅ Selesai | `firestore_service.dart` |
| Notification CRUD | ✅ Selesai | `firestore_service.dart` |
| Gallery CRUD | ✅ Selesai | `firestore_service.dart` |
| Storage Service | ✅ Selesai | `storage_service.dart` |
| Permission Service | ✅ Selesai | `permission_service.dart` |
| **Live Touring Map** | ✅ **SELESAI** | **Lihat bagian 17** |

### Fitur Belum Dibuat

| Fitur | Prioritas | Keterangan |
|-------|-----------|-----------|
| Chat Touring (full) | 🟡 Sedang | Optimasi UI chat |
| Gallery Touring (upload) | 🟡 Sedang | Tambah fitur upload foto |
| Playlist Touring | 🟢 Rendah | Integrasi musik |
| SOS Darurat (real) | 🟡 Sedang | Notifikasi ke semua anggota |
| Riwayat Touring | 🟢 Rendah | History touring user |
| Push Notification | 🟡 Sedang | FirebaseThe file got truncated. Let me read the current state to fix it properly:
<read_file>
<path>
d:/wacana_style_tools/README.md</path>
</read_file>
