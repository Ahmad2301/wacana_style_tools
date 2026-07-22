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
17. [Cara Menambah Fitur](#17-cara-menambah-fitur)
18. [Cara Mengubah Halaman](#18-cara-mengubah-halaman)
19. [Dependency Diagram](#19-dependency-diagram)
20. [TODO](#20-todo)
21. [Catatan Developer](#21-catatan-developer)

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

---

## 2. Struktur Folder

```
wacana_style_tools/
├── android/                    # Konfigurasi platform Android
│   ├── app/
│   │   ├── build.gradle.kts    # Build config Android
│   │   ├── google-services.json # Firebase config Android
│   │   └── src/
│   │       ├── debug/
│   │       ├── main/           # AndroidManifest, Kotlin, Resources
│   │       └── profile/
│   └── gradle/wrapper/
├── build/                      # Output build (generated)
├── ios/                        # Konfigurasi platform iOS
│   ├── Flutter/
│   ├── Runner/
│   └── Runner.xcodeproj/
├── lib/                        # *** KODE UTAMA APLIKASI ***
│   ├── config/                 # Konfigurasi global
│   ├── models/                 # Data model / entity classes
│   ├── providers/              # Riverpod providers
│   ├── repositories/           # Repository pattern (jembatan service ke provider)
│   ├── screens/                # Seluruh halaman UI
│   │   ├── auth/               # Halaman autentikasi
│   │   │   ├── login/
│   │   │   └── register/
│   │   ├── dashboard/          # Halaman dashboard utama
│   │   │   ├── home/           # Halaman Home + widget
│   │   │   └── profile/        # Halaman Profil + Settings
│   │   └── splash/             # Splash screen + RouteGuard
│   └── services/               # Service layer (Firebase, Storage, dll)
├── linux/                      # Konfigurasi platform Linux
├── macos/                      # Konfigurasi platform macOS
├── test/                       # Unit & widget tests
├── web/                        # Konfigurasi platform Web
├── windows/                    # Konfigurasi platform Windows
├── pubspec.yaml                # Dependencies & metadata
├── pubspec.lock                # Lock file dependencies
├── analysis_options.yaml       # Konfigurasi linter Dart
├── firebase.json               # Konfigurasi Firebase CLI
├── TODO.md                     # Catatan development & roadmap
└── README.md                   # Dokumentasi project (file ini)
```

### Fungsi Setiap Folder di `lib/`

| Folder | Fungsi |
|--------|--------|
| `lib/config/` | Berisi konstanta global (collection names, field names, default values) |
| `lib/models/` | Berisi class data model yang merepresentasikan struktur dokumen Firestore |
| `lib/providers/` | Berisi Riverpod provider untuk state management dan dependency injection |
| `lib/repositories/` | Berisi repository pattern yang menjadi jembatan antara provider dan service |
| `lib/screens/` | Berisi seluruh halaman UI, dibagi per fitur (auth, dashboard, splash) |
| `lib/services/` | Berisi service yang berinteraksi langsung dengan Firebase dan API eksternal |

---

## 3. Struktur File

Berikut adalah daftar **SELURUH** file `.dart` dalam project beserta fungsinya.

### File Utama

| File | Fungsi |
|------|--------|
| `lib/main.dart` | Entry point aplikasi. Inisialisasi Firebase, request permission, dan menjalankan `WacanaStyleToolsApp` |

### Config

| File | Fungsi |
|------|--------|
| `lib/config/constants.dart` | Berisi konstanta global: nama collection Firestore, default values, pagination limit, path Storage |
| `lib/config/firestore_fields.dart` | Berisi semua field name yang digunakan di Firestore untuk setiap collection |

### Models

| File | Fungsi |
|------|--------|
| `lib/models/app_user.dart` | Model data untuk user. Field: uid, name, email, phone, motorcycle, community, bio, photoUrl, role, isPremium, lastLocation, createdAt, updatedAt, lastLogin |
| `lib/models/touring.dart` | Model data untuk Touring + TouringMember + TouringStatus enum. Field: touringId, title, description, destination, meetingPoint, meetingPointGeo, ownerUid, status, startTime, endTime, maxMembers, route, memberCount, createdAt |

### Services

| File | Fungsi |
|------|--------|
| `lib/services/auth_service.dart` | Service autentikasi: login, register, logout, authStateChanges. Membuat user profile di Firestore saat register |
| `lib/services/firestore_service.dart` | Service utama CRUD Firestore untuk: users, tourings, members, messages, notifications, gallery |
| `lib/services/storage_service.dart` | Service upload/download/delete file ke Firebase Storage. Path helper untuk avatar, gallery, dokumen, chat |
| `lib/services/permission_service.dart` | Service sederhana untuk mendaftar permission names yang dibutuhkan per platform (Android/iOS) |

### Repositories

| File | Fungsi |
|------|--------|
| `lib/repositories/auth_repository.dart` | Repository auth yang membungkus AuthService. Method: authStateChanges(), login(), register(), logout() |
| `lib/repositories/user_repository.dart` | Repository user yang membungkus FirestoreService. Method: userStream(), updateProfile(), updatePhotoUrl(), updateLastLocation() |

### Providers

| File | Fungsi |
|------|--------|
| `lib/providers/providers.dart` | Mendefinisikan semua provider Riverpod: FirebaseAuth, Firestore, Storage, Service, Repository |
| `lib/providers/auth_provider.dart` | Provider untuk auth state: `authStateProvider` (StreamProvider<User?>) |
| `lib/providers/user_provider.dart` | Provider untuk user data: `userDocProvider` (StreamProvider<AppUser?>), `currentUidProvider` (Provider<String?>) |

### Screens — Auth

| File | Fungsi |
|------|--------|
| `lib/screens/auth/login/login_screen.dart` | Halaman login dengan dark theme glassmorphism. Form: email, password, remember me, link ke register, lupa password |
| `lib/screens/auth/login/remember_me.dart` | Placeholder file (hanya komentar) untuk konsistensi folder |
| `lib/screens/auth/register/register_screen.dart` | Halaman register dengan dark theme glassmorphism. Form: nama, email, password, konfirmasi password, merek motor (dropdown) |

### Screens — Dashboard

| File | Fungsi |
|------|--------|
| `lib/screens/dashboard/dashboard_screen.dart` | Halaman utama setelah login. Bottom Navigation custom dengan 3 tab: Home, Profil, Pengaturan |
| `lib/screens/dashboard/home/home_screen.dart` | Halaman Home: header (avatar+sapaan), tools grid (8 item), touring terbaru, notifikasi + `recentTouringsProvider` |
| `lib/screens/dashboard/home/widgets/tool_card.dart` | Widget ToolCard: icon + title, dipakai di grid tools HomeScreen |
| `lib/screens/dashboard/home/widgets/notification_card.dart` | Widget NotificationCard: avatar + accountName + message, dipakai di notifikasi HomeScreen |
| `lib/screens/dashboard/home/widgets/touring_card.dart` | Widget TouringCard: menampilkan info touring (title, destination, status, memberCount), dipakai di touring terbaru HomeScreen |
| `lib/screens/dashboard/profile/profile_screen.dart` | Halaman profil: menampilkan dan mengedit data user (nama, HP, motor, komunitas, bio), avatar, logout |
| `lib/screens/dashboard/profile/settings_screen.dart` | Halaman pengaturan: Edit Profil, Dark Mode (placeholder), Tentang, Kebijakan Privasi, Logout |

### Screens — Splash

| File | Fungsi |
|------|--------|
| `lib/screens/splash/splash_screen.dart` | Splash screen animasi dengan ring RPM, progress bar, engine simulation log |
| `lib/screens/splash/route_guard.dart` | RouteGuard — root widget aplikasi. Menggunakan `authStateProvider` untuk menentukan apakah menampilkan Auth stack atau Dashboard |

### File Lama (Tidak Dipakai / Legacy)

| File | Fungsi | Status |
|------|--------|--------|
| `lib/SplashScreen.dart` | Splash screen lama — navigasi manual ke LoginScreen | ⚠️ Legacy (tidak direferensi) |
| `lib/login.dart` | Login screen lama — UI putih dengan form sederhana | ⚠️ Legacy (tidak direferensi) |
| `lib/daftar.dart` | Register screen lama — UI putih dengan form lengkap | ⚠️ Legacy (tidak direferensi) |
| `lib/firebase_options.dart` | Konfigurasi Firebase per platform (auto-generated oleh FlutterFire CLI) | ✅ Dipakai |

### Test Files

| File | Fungsi |
|------|--------|
| `test/widget_test.dart` | Widget test: memastikan `WacanaStyleToolsApp` menampilkan title |
| `test/permission_service_test.dart` | Unit test: memverifikasi permission names untuk Android dan iOS |

---

## 4. Halaman Aplikasi

### 1. RouteGuard (Root)

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Root widget yang menampilkan Splash/Login/Dashboard berdasarkan auth state |
| **File** | `lib/screens/splash/route_guard.dart` |
| **Widget Utama** | `ConsumerWidget` + `Navigator` (nested untuk auth) |
| **Provider** | `authStateProvider` |
| **Alur** | `loading` → SplashScreen, `data(null)` → _AuthNavigator, `data(user)` → DashboardScreen |

### 2. SplashScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Animasi loading dengan tema engine/motor: ring RPM, progress bar, log ECU |
| **File** | `lib/screens/splash/splash_screen.dart` |
| **Dipanggil dari** | RouteGuard saat authState dalam state loading |
| **Catatan** | Hanya tampilan, navigasi dikontrol RouteGuard |

### 3. LoginScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman login dengan dark theme glassmorphism |
| **File** | `lib/screens/auth/login/login_screen.dart` |
| **Widget Utama** | Glass card, TextFormField email/password, ElevatedButton login |
| **Provider** | `authRepositoryProvider` |
| **Repository** | `AuthRepository.login()` |
| **Service** | `AuthService.login()` → `FirebaseAuth.signInWithEmailAndPassword()` + `FirestoreService.updateLastLogin()` |

### 4. RegisterScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman register dengan dark theme glassmorphism |
| **File** | `lib/screens/auth/register/register_screen.dart` |
| **Widget Utama** | Glass card, TextFormField (nama, email, password, confirm password), DropdownButtonFormField (merek motor) |
| **Provider** | `authRepositoryProvider` |
| **Repository** | `AuthRepository.register()` |
| **Service** | `AuthService.register()` → `FirebaseAuth.createUserWithEmailAndPassword()` + `FirestoreService.createUserProfile()` |

### 5. DashboardScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman utama setelah login. Bottom navigation dengan 3 tab |
| **File** | `lib/screens/dashboard/dashboard_screen.dart` |
| **Widget Utama** | Scaffold, custom BottomNavigation, AnimatedSwitcher |
| **Provider** | `userDocProvider` (untuk guard jika user null) |
| **Tab** | Home (index 0), Profil (index 1), Pengaturan (index 2) |

### 6. HomeScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman utama dashboard: header, tools grid, touring terbaru, notifikasi |
| **File** | `lib/screens/dashboard/home/home_screen.dart` |
| **Widget Utama** | CircleAvatar (header), GridView (tools), Column (touring cards), Column (notification cards) |
| **Provider** | `userDocProvider`, `recentTouringsProvider` (FutureProvider lokal), `firestoreServiceProvider` |
| **Service** | `FirestoreService.getRecentTourings()` |

### 7. ProfileScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Melihat dan mengedit profil user |
| **File** | `lib/screens/dashboard/profile/profile_screen.dart` |
| **Widget Utama** | Form dengan field: nama, HP, motor, komunitas, bio. Avatar + kamera icon |
| **Provider** | `userDocProvider`, `userRepositoryProvider`, `authRepositoryProvider` |
| **Repository** | `UserRepository.updateProfile()` |

### 8. SettingsScreen

| Atribut | Keterangan |
|---------|-----------|
| **Fungsi** | Halaman pengaturan aplikasi |
| **File** | `lib/screens/dashboard/profile/settings_screen.dart` |
| **Widget Utama** | ListView dengan menu items: Edit Profil, Dark Mode (placeholder), Tentang, Kebijakan Privasi, Logout |
| **Provider** | `authRepositoryProvider` |
| **Repository** | `AuthRepository.logout()` |
| **Firestore Collection** | Tidak langsung (hanya logout dari Auth) |

---

## 5. Widget

### ToolCard

| Atribut | Keterangan |
|---------|-----------|
| **File** | `lib/screens/dashboard/home/widgets/tool_card.dart` |
| **Fungsi** | Menampilkan satu tool dengan icon dan title dalam grid |
| **Dipakai di** | HomeScreen → `_buildToolsGrid()` |
| **Parameter** | `icon` (IconData), `title` (String), `onTap` (VoidCallback?) |

### NotificationCard

| Atribut | Keterangan |
|---------|-----------|
| **File** | `lib/screens/dashboard/home/widgets/notification_card.dart` |
| **Fungsi** | Menampilkan notifikasi dengan avatar, nama akun, dan pesan |
| **Dipakai di** | HomeScreen → `_buildNotifications()` |
| **Parameter** | `accountName` (String), `message` (String), `avatarUrl` (String?) |

### TouringCard

| Atribut | Keterangan |
|---------|-----------|
| **File** | `lib/screens/dashboard/home/widgets/touring_card.dart` |
| **Fungsi** | Menampilkan informasi touring: title, destination, status, member count |
| **Dipakai di** | HomeScreen → `_buildRecentTourings()` |
| **Parameter** | `touring` (Touring model), `onTap` (VoidCallback?) |
| **Fitur** | Status chip dengan warna berbeda: planning (orange), ongoing (green), completed (grey), cancelled (red) |

### Widget Lain (Inline / Private)

| Widget | File | Fungsi |
|--------|------|--------|
| `_AuthNavigator` | `route_guard.dart` | Nested Navigator untuk auth stack (Login ↔ Register) |
| `_NavItem` | `dashboard_screen.dart` | Data class untuk item bottom navigation |
| `_ToolItem` | `home_screen.dart` | Data class untuk item tools grid |
| `_NotifItem` | `home_screen.dart` | Data class untuk item notifikasi |
| `_RingPainter` | `splash_screen.dart` | CustomPainter untuk ring animasi di splash |
| `RecentTouringsProvider` | `home_screen.dart` | FutureProvider lokal untuk mengambil touring terbaru |

---

## 6. Provider

### `authStateProvider` — `lib/providers/auth_provider.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `StreamProvider<User?>` |
| **Fungsi** | Memantau perubahan status autentikasi Firebase |
| **Mengambil data dari** | `AuthRepository.authStateChanges()` → `AuthService.authStateChanges()` → `FirebaseAuth.authStateChanges()` |
| **Dipakai oleh** | `RouteGuard`, `userDocProvider`, `currentUidProvider` |

### `userDocProvider` — `lib/providers/user_provider.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `StreamProvider.autoDispose<AppUser?>` |
| **Fungsi** | Provider streaming data user dari Firestore berdasarkan UID yang sedang login |
| **Mengambil data dari** | `UserRepository.userStream(uid)` → `FirestoreService.userDocStream(uid)` |
| **Dipakai oleh** | `DashboardScreen`, `HomeScreen`, `ProfileScreen` |

### `currentUidProvider` — `lib/providers/user_provider.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<String?>` |
| **Fungsi** | Mendapatkan UID user yang sedang login |
| **Mengambil data dari** | `authStateProvider` |
| **Dipakai oleh** | (Tersedia untuk digunakan oleh fitur lain) |

### `firebaseAuthProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<FirebaseAuth>` |
| **Fungsi** | Provider instance FirebaseAuth |
| **Mengambil data dari** | `FirebaseAuth.instance` |

### `firestoreProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<FirebaseFirestore>` |
| **Fungsi** | Provider instance Firestore |
| **Mengambil data dari** | `FirebaseFirestore.instance` |

### `firebaseStorageProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<FirebaseStorage>` |
| **Fungsi** | Provider instance Firebase Storage |
| **Mengambil data dari** | `FirebaseStorage.instance` |

### `firestoreServiceProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<FirestoreService>` |
| **Fungsi** | Provider untuk FirestoreService |
| **Mengambil data dari** | `FirestoreService(firestore: firestoreProvider)` |

### `storageServiceProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<StorageService>` |
| **Fungsi** | Provider untuk StorageService |
| **Mengambil data dari** | `StorageService(storage: firebaseStorageProvider)` |

### `authServiceProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<AuthService>` |
| **Fungsi** | Provider untuk AuthService |
| **Mengambil data dari** | `AuthService(auth: firebaseAuthProvider, firestoreService: firestoreServiceProvider)` |

### `authRepositoryProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<AuthRepository>` |
| **Fungsi** | Provider untuk AuthRepository |
| **Mengambil data dari** | `AuthRepository(authServiceProvider)` |

### `userRepositoryProvider` — `lib/providers/providers.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `Provider<UserRepository>` |
| **Fungsi** | Provider untuk UserRepository |
| **Mengambil data dari** | `UserRepository(firestoreServiceProvider)` |

### `recentTouringsProvider` — `lib/screens/dashboard/home/home_screen.dart`

| Atribut | Keterangan |
|---------|-----------|
| **Tipe** | `FutureProvider<List<Touring>>` |
| **Fungsi** | Provider lokal (di file HomeScreen) untuk mengambil touring terbaru |
| **Mengambil data dari** | `FirestoreService.getRecentTourings(limit: 5)` |

---

## 7. Repository

### AuthRepository

| Atribut | Keterangan |
|---------|-----------|
| **File** | `lib/repositories/auth_repository.dart` |
| **Fungsi** | Membungkus AuthService, menyediakan API untuk autentikasi |
| **Dipakai oleh** | `authRepositoryProvider` → digunakan di LoginScreen, RegisterScreen, ProfileScreen, SettingsScreen |

**Method:**

| Method | Parameter | Return | Deskripsi |
|--------|-----------|--------|-----------|
| `authStateChanges()` | - | `Stream<User?>` | Stream perubahan auth state |
| `login()` | `email`, `password` | `Future<void>` | Login email/password |
| `register()` | `name`, `email`, `password`, `motorcycle` | `Future<void>` | Register akun baru |
| `logout()` | - | `Future<void>` | Logout dari Firebase |

### UserRepository

| Atribut | Keterangan |
|---------|-----------|
| **File** | `lib/repositories/user_repository.dart` |
| **Fungsi** | Membungkus FirestoreService untuk operasi CRUD user |
| **Dipakai oleh** | `userRepositoryProvider` → digunakan di ProfileScreen, userDocProvider |

**Method:**

| Method | Parameter | Return | Deskripsi |
|--------|-----------|--------|-----------|
| `userStream()` | `uid` | `Stream<AppUser?>` | Stream realtime data user |
| `updateProfile()` | `uid`, `name`, `phone`, `motorcycle`, `community`, `bio` | `Future<void>` | Update profil user |
| `updatePhotoUrl()` | `uid`, `photoUrl` | `Future<void>` | Update URL foto profil |
| `updateLastLocation()` | `uid`, `latitude`, `longitude` | `Future<void>` | Update lokasi terakhir |

---

## 8. Service

### AuthService — `lib/services/auth_service.dart`

**Dependencies:** `FirebaseAuth`, `FirestoreService`

| Method | Parameter | Return | Deskripsi |
|--------|-----------|--------|-----------|
| `authStateChanges()` | - | `Stream<User?>` | Stream perubahan state autentikasi |
| `currentUser` (getter) | - | `User?` | User yang sedang login |
| `login()` | `email`, `password` | `Future<void>` | Login + update lastLogin |
| `register()` | `name`, `email`, `password`, `motorcycle` | `Future<void>` | Register + create user profile di Firestore |
| `logout()` | - | `Future<void>` | Sign out dari Firebase Auth |

**Flow Register:**
1. `FirebaseAuth.createUserWithEmailAndPassword()` → buat akun Firebase Auth
2. `FirestoreService.createUserProfile()` → buat dokumen user di Firestore

**Flow Login:**
1. `FirebaseAuth.signInWithEmailAndPassword()` → autentikasi
2. `FirestoreService.updateLastLogin()` → update timestamp login

### FirestoreService — `lib/services/firestore_service.dart`

**Dependencies:** `FirebaseFirestore`

**Collection References:**
- `_users` → `AppConstants.usersCollection` ('users')
- `_tourings` → `AppConstants.touringsCollection` ('tourings')
- `_notifications` → `AppConstants.notificationsCollection` ('notifications')
- `_gallery` → `AppConstants.galleryCollection` ('gallery')

**Method Groups:**

#### User Methods
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `createUserProfile()` | `uid`, `name`, `email`, `motorcycle`, `phone`, `community`, `bio`, `photoUrl`, `role`, `isPremium` | Buat dokumen user baru |
| `userDocStream()` | `uid` | Stream realtime data user |
| `getUserDocOnce()` | `uid` | Ambil data user sekali |
| `updateUserProfile()` | `uid`, `name?`, `phone?`, `motorcycle?`, `community?`, `bio?` | Update profil user |
| `updatePhotoUrl()` | `uid`, `photoUrl` | Update foto profil |
| `updateLastLocation()` | `uid`, `location` (GeoPoint) | Update lokasi |
| `updateLastLogin()` | `uid` | Update timestamp login |

#### Touring Methods
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `createTouring()` | `touringData` | Buat touring baru, return ID |
| `updateTouring()` | `touringId`, `data` | Update data touring |
| `deleteTouring()` | `touringId` | Hapus touring + subcollection members & messages |
| `touringDocStream()` | `touringId` | Stream realtime data touring |
| `getTouringDocOnce()` | `touringId` | Ambil data touring sekali |
| `getRecentTourings()` | `limit` (default 10) | Ambil touring terbaru |
| `activeTouringsStream()` | - | Stream touring dengan status 'ongoing' |

#### Member Methods (Subcollection)
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `addMember()` | `touringId`, `uid`, `role` | Tambah anggota ke touring |
| `removeMember()` | `touringId`, `uid` | Hapus anggota dari touring |
| `membersStream()` | `touringId` | Stream anggota touring |
| `getMembers()` | `touringId` | Ambil daftar anggota |
| `isMember()` | `touringId`, `uid` | Cek apakah user sudah join |

#### Message Methods (Subcollection)
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `sendMessage()` | `touringId`, `messageData` | Kirim pesan di touring room |
| `messagesStream()` | `touringId`, `limit` | Stream pesan touring |
| `markMessageRead()` | `touringId`, `messageId`, `uid` | Tandai pesan sudah dibaca |

#### Notification Methods
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `createNotification()` | `notifData` | Buat notifikasi baru |
| `userNotificationsStream()` | `uid`, `limit` | Stream notifikasi user |
| `markNotificationRead()` | `notificationId` | Tandai notifikasi sudah dibaca |
| `markAllNotificationsRead()` | `uid` | Tandai semua notifikasi sudah dibaca |

#### Gallery Methods
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `addGalleryImage()` | `touringId`, `imageUrl`, `uploadedBy`, `caption?` | Tambah foto galeri |
| `deleteGalleryImage()` | `imageId` | Hapus foto galeri |
| `galleryStream()` | `touringId`, `limit` | Stream foto galeri |
| `getGalleryPhotos()` | `touringId`, `limit` | Ambil foto galeri sekali |

#### General Methods
| Method | Parameter | Deskripsi |
|--------|-----------|-----------|
| `collection()` | `name` | Referensi collection dinamis |
| `batch()` | - | Write batch Firestore |
| `serverTimestamp` (getter) | - | Timestamp server saat ini |

### StorageService — `lib/services/storage_service.dart`

**Dependencies:** `FirebaseStorage`

| Method | Parameter | Return | Deskripsi |
|--------|-----------|--------|-----------|
| `uploadFile()` | `path`, `file` | `Future<String>` | Upload file dari path lokal, return download URL |
| `uploadBytes()` | `path`, `bytes`, `contentType?` | `Future<String>` | Upload byte data, return download URL |
| `deleteFile()` | `path` | `Future<void>` | Hapus file di Storage |
| `getDownloadUrl()` | `path` | `Future<String>` | Dapatkan download URL |

**Static Path Helpers:**
| Method | Return Path Format |
|--------|-------------------|
| `avatarPath(uid, ext)` | `avatars/{uid}/profile.{ext}` |
| `galleryPath(touringId, imageId, ext)` | `gallery/{touringId}/{imageId}.{ext}` |
| `documentPath(touringId, fileName)` | `documents/{touringId}/{fileName}` |
| `chatImagePath(touringId, messageId, ext)` | `chat/{touringId}/{messageId}.{ext}` |

### PermissionService — `lib/services/permission_service.dart`

| Method | Parameter | Return | Deskripsi |
|--------|-----------|--------|-----------|
| `buildRequestedPermissionNames()` | `isAndroid`, `isIOS` | `List<String>` | Daftar permission names per platform |

---

## 9. Model

### AppUser — `lib/models/app_user.dart`

**Dokumen Firestore:** `users/{uid}`

**Fields:**

| Field | Tipe Dart | Tipe Firestore | Default | Deskripsi |
|-------|-----------|---------------|---------|-----------|
| `uid` | `String` | `string` | - | Unique ID user |
| `name` | `String` | `string` | - | Nama lengkap |
| `email` | `String` | `string` | - | Alamat email |
| `phone` | `String` | `string` | `''` | Nomor HP |
| `motorcycle` | `String` | `string` | `''` | Merek motor |
| `community` | `String` | `string` | `'Wacana Style'` | Nama komunitas |
| `bio` | `String` | `string` | `''` | Bio singkat |
| `photoUrl` | `String` | `string` | `''` | URL foto profil |
| `role` | `String` | `string` | `'user'` | Role user |
| `isPremium` | `bool` | `boolean` | `false` | Status premium |
| `lastLocation` | `GeoPoint?` | `geopoint` | `null` | Lokasi terakhir |
| `createdAt` | `DateTime?` | `timestamp` | `null` | Waktu dibuat |
| `updatedAt` | `DateTime?` | `timestamp` | `null` | Waktu diupdate |
| `lastLogin` | `DateTime?` | `timestamp` | `null` | Waktu login terakhir |

**Method:**
- `AppUser.fromFirestore(doc)` — Factory constructor dari DocumentSnapshot
- `toMap()` — Konversi ke Map untuk Firestore
- `copyWith(...)` — Copy dengan field tertentu diubah

**Digunakan oleh:** `userDocProvider`, `UserRepository`, `ProfileScreen`, `HomeScreen`

### Touring — `lib/models/touring.dart`

**Dokumen Firestore:** `tourings/{touringId}`

**Fields:**

| Field | Tipe Dart | Tipe Firestore | Default | Deskripsi |
|-------|-----------|---------------|---------|-----------|
| `touringId` | `String` | `string` | - | Unique ID touring |
| `title` | `String` | `string` | - | Judul touring |
| `description` | `String` | `string` | `''` | Deskripsi touring |
| `destination` | `String` | `string` | - | Destinasi |
| `meetingPoint` | `String` | `string` | - | Titik kumpul |
| `meetingPointGeo` | `GeoPoint?` | `geopoint` | `null` | Koordinat titik kumpul |
| `ownerUid` | `String` | `string` | - | Pembuat touring |
| `status` | `TouringStatus` | `string` | `planning` | Status touring |
| `startTime` | `DateTime` | `timestamp` | - | Waktu mulai |
| `endTime` | `DateTime?` | `timestamp` | `null` | Waktu selesai |
| `maxMembers` | `int` | `integer` | `20` | Maksimal anggota |
| `route` | `List<GeoPoint>?` | `array<geopoint>` | `null` | Rute perjalanan |
| `memberCount` | `int` | `integer` | `0` | Jumlah anggota |
| `createdAt` | `DateTime` | `timestamp` | - | Waktu dibuat |

**Method:**
- `Touring.fromFirestore(doc)` — Factory constructor
- `toMap()` — Konversi ke Map
- `copyWith(...)` — Copy dengan perubahan

**Digunakan oleh:** `recentTouringsProvider`, `TouringCard`, `HomeScreen`

### TouringMember (Subcollection)

**Dokumen Firestore:** `tourings/{touringId}/members/{uid}`

| Field | Tipe | Deskripsi |
|-------|------|-----------|
| `uid` | `String` | ID user |
| `role` | `String` | Role member ('member') |
| `joinedAt` | `DateTime` | Waktu bergabung |

### TouringStatus (Enum)

| Nilai | String Value | Label |
|-------|-------------|-------|
| `planning` | `'planning'` | Direncanakan |
| `ongoing` | `'ongoing'` | Berlangsung |
| `completed` | `'completed'` | Selesai |
| `cancelled` | `'cancelled'` | Dibatalkan |

---

## 10. Firebase

### Firebase Project
- **Project ID:** `wacana-style-tools`
- **Storage Bucket:** `wacana-style-tools.firebasestorage.app`
- **Web API Key:** `AIzaSyBpCudi9Uv5oEc6_7-DOaEXeuvjzkUZ9P8`

### Authentication

**Metode:**
- Email/Password (Firebase Auth)

**Flow Login:**
1. User input email + password
2. Validasi form (format email, password min 8 karakter)
3. `AuthRepository.login()` dipanggil
4. `AuthService.login()` → `FirebaseAuth.signInWithEmailAndPassword()`
5. Jika sukses → `FirestoreService.updateLastLogin()` (update timestamp)
6. `authStateProvider` otomatis terupdate → `RouteGuard` rebuild → DashboardScreen

**Flow Register:**
1. User input nama, email, password, konfirmasi password, merek motor
2. Validasi form
3. `AuthRepository.register()` dipanggil
4. `AuthService.register()` → `FirebaseAuth.createUserWithEmailAndPassword()`
5. Jika sukses → `FirestoreService.createUserProfile()` (buat dokumen user)
6. `authStateProvider` otomatis terupdate → DashboardScreen

**Flow Logout:**
1. Tombol logout di ProfileScreen atau SettingsScreen
2. `AuthRepository.logout()` → `AuthService.logout()` → `FirebaseAuth.signOut()`
3. `authStateProvider` terupdate → `RouteGuard` rebuild → AuthNavigator (LoginScreen)

### Firestore

**Project ID:** `wacana-style-tools`

**Collection & Struktur Dokumen:**

```
users/{uid}
├── uid: string
├── name: string
├── email: string
├── phone: string
├── motorcycle: string
├── community: string
├── bio: string
├── photoUrl: string
├── role: string
├── isPremium: boolean
├── lastLocation: geopoint (nullable)
├── createdAt: timestamp
├── updatedAt: timestamp
└── lastLogin: timestamp

tourings/{touringId}
├── touringId: string
├── title: string
├── description: string
├── destination: string
├── meetingPoint: string
├── meetingPointGeo: geopoint (nullable)
├── ownerUid: string
├── status: string (planning|ongoing|completed|cancelled)
├── startTime: timestamp
├── endTime: timestamp (nullable)
├── maxMembers: integer
├── route: array<geopoint> (nullable)
├── members: integer (member count)
└── createdAt: timestamp
│
├── members/{uid}
│   ├── uid: string
│   ├── role: string
│   └── joinedAt: timestamp
│
└── messages/{messageId}
    ├── messageId: string
    ├── senderUid: string
    ├── message: string
    ├── image: string (nullable)
    ├── createdAt: timestamp
    ├── isRead: boolean
    └── readBy: array<string>

notifications/{notificationId}
├── notificationId: string
├── receiverUid: string
├── title: string
├── body: string
├── type: string (touring|chat|join|sos)
├── data: map (nullable)
├── isRead: boolean
├── touringRef: string (nullable)
└── createdAt: timestamp

gallery/{imageId}
├── imageId: string
├── touringId: string
├── imageUrl: string
├── uploadedBy: string
├── caption: string (nullable)
└── createdAt: timestamp
```

### Storage

**Bucket:** `wacana-style-tools.firebasestorage.app`

**Struktur Path:**

```
avatars/{uid}/profile.{ext}
gallery/{touringId}/{imageId}.{ext}
documents/{touringId}/{fileName}
chat/{touringId}/{messageId}.{ext}
```

### Firebase Security Rules (yang harus diterapkan)

> ⚠️ **Catatan:** File `firebase.rules` tidak ditemukan di project. Rules belum dikonfigurasi di repo.

---

## 11. Routing

Aplikasi menggunakan **routing sederhana tanpa package GoRouter**. RouteGuard sebagai root widget yang menentukan halaman berdasarkan auth state.

### Diagram Alur

```
main()
  │
  ├── Firebase.initializeApp()
  ├── requestInitialPermissions()
  └── runApp(ProviderScope(WacanaStyleToolsApp))
        │
        └── RouteGuard (ConsumerWidget)
              │
              ├── loading → SplashScreen
              │
              ├── data(null) → _AuthNavigator (Nested Navigator)
              │     │
              │     ├── '/' (default) → LoginScreen
              │     │     └── tekan "Belum punya akun? Daftar"
              │     │           └── Navigator.pushNamed('/register') → RegisterScreen
              │     │
              │     └── '/register' → RegisterScreen
              │           └── tekan "Sudah punya akun? Login"
              │                 └── Navigator.pop() → LoginScreen
              │
              └── data(user) → DashboardScreen
                    │
                    ├── Tab 0 (Home) → HomeScreen
                    ├── Tab 1 (Profil) → ProfileScreen
                    └── Tab 2 (Pengaturan) → SettingsScreen
```

### Detail Routing

| Route | Screen | Navigator |
|-------|--------|-----------|
| Root (otomatis oleh RouteGuard) | SplashScreen / LoginScreen / RegisterScreen / DashboardScreen | Root (MaterialApp) |
| `/login` (di auth navigator) | LoginScreen | Nested Navigator |
| `/register` (di auth navigator) | RegisterScreen | Nested Navigator |

**Catatan:** Tidak ada route konvensional. RouteGuard menggunakan `Navigator.onGenerateRoute` hanya untuk auth stack (Login ↔ Register). Dashboard menggunakan bottom navigation index, bukan route.

---

## 12. Dashboard

### Struktur Dashboard

```
DashboardScreen (ConsumerStatefulWidget)
│
├── Body (berdasarkan _index)
│   ├── 0 → HomeScreen
│   ├── 1 → ProfileScreen
│   └── 2 → SettingsScreen
│
└── Bottom Navigation Bar (Custom)
    ├── Home (icon: home_outlined / home_rounded)
    ├── Profil (icon: person_outline_rounded / person_rounded)
    └── Pengaturan (icon: settings_outlined / settings_rounded)
```

### Bottom Navigation

Bottom navigation adalah **custom widget** (bukan `BottomNavigationBar` bawaan Flutter). Menggunakan:
- `Container` dengan background `#ECECEC` dan border radius 36
- `Row` dengan `GestureDetector` untuk setiap item
- `AnimatedContainer` untuk efek transisi selected state
- Setiap item memiliki icon + label dengan style berbeda saat aktif/tidak

### Provider yang Digunakan

| Provider | Fungsi di Dashboard |
|----------|---------------------|
| `userDocProvider` | Untuk guard: jika user null tampilkan "Profil tidak ditemukan" |

---

## 13. Home

### Struktur HomeScreen

```
HomeScreen (ConsumerWidget)
│
├── HEADER (file home_screen.dart)
│   ├── CircleAvatar (foto user / icon default)
│   ├── Greeting "Halo, {name}" + community
│   └── Logo "WACANA" (black box + red rotated badge)
│
├── TOOLS GRID (file home_screen.dart + tool_card.dart)
│   ├── GridView 4 kolom
│   ├── ToolCard widget (8 item):
│   │   1. Live Lokasi (location_on_rounded)
│   │   2. Touring (route_rounded)
│   │   3. Chat (chat_bubble_rounded)
│   │   4. Playlist (headphones_rounded)
│   │   5. Share Dok (upload_file_rounded)
│   │   6. Galeri (photo_library_rounded)
│   │   7. SOS (warning_rounded)
│   │   8. Notif (notifications_rounded)
│   └── Masing-masing ToolCard memiliki onTap (belum diimplementasi)
│
├── TOURING TERBARU (file home_screen.dart + touring_card.dart)
│   ├── Data dari recentTouringsProvider (FirestoreService.getRecentTourings)
│   ├── Tiap item: TouringCard widget
│   └── Jika kosong: empty state dengan icon route_outlined
│
└── NOTIFIKASI (file home_screen.dart + notification_card.dart)
    ├── Data hardcoded (belum real dari Firestore)
    ├── Tiap item: NotificationCard widget
    └── Ada "Lihat lainnya..." button
```

### Letak File per Bagian

| Bagian | File | Fungsi |
|--------|------|--------|
| Header | `home_screen.dart` → `_buildHeader()` | Menampilkan avatar, sapaan, logo |
| Tools Grid | `home_screen.dart` → `_buildToolsGrid()` | Grid 8 tools |
| Tool Item | `tool_card.dart` → `ToolCard` | Widget setiap tool |
| Touring Terbaru | `home_screen.dart` → `_buildRecentTourings()` | List touring dari Firestore |
| Touring Card | `touring_card.dart` → `TouringCard` | Widget card touring |
| Notifikasi | `home_screen.dart` → `_buildNotifications()` | List notifikasi |
| Notif Card | `notification_card.dart` → `NotificationCard` | Widget card notifikasi |

---

## 14. Firestore

Detail collection & field sudah dijelaskan di [Bagian 10 — Firestore](#firestore).

Ringkasan collection:

| Collection | Path | Deskripsi | Status |
|------------|------|-----------|--------|
| `users` | `/users/{uid}` | Data profil user | ✅ Aktif (create, read, update) |
| `tourings` | `/tourings/{touringId}` | Data touring | ✅ Aktif (CRUD via FirestoreService) |
| `tourings/{id}/members` | `/tourings/{id}/members/{uid}` | Anggota touring | ✅ Aktif (CRUD via FirestoreService) |
| `tourings/{id}/messages` | `/tourings/{id}/messages/{messageId}` | Chat per touring | ✅ Aktif (CRUD via FirestoreService) |
| `notifications` | `/notifications/{notificationId}` | Notifikasi user | ✅ Aktif (CRUD via FirestoreService) |
| `gallery` | `/gallery/{imageId}` | Galeri foto | ✅ Aktif (CRUD via FirestoreService) |

---

## 15. Assets

### Web Assets

| File | Path | Deskripsi |
|------|------|-----------|
| `favicon.png` | `web/favicon.png` | Favicon web |
| `index.html` | `web/index.html` | Entry point web |
| `manifest.json` | `web/manifest.json` | Manifest PWA |
| `Icon-192.png` | `web/icons/` | Icon 192x192 |
| `Icon-512.png` | `web/icons/` | Icon 512x512 |
| `Icon-maskable-192.png` | `web/icons/` | Icon maskable 192x192 |
| `Icon-maskable-512.png` | `web/icons/` | Icon maskable 512x512 |

### Android Assets

| File | Path | Deskripsi |
|------|------|-----------|
| `ic_launcher.png` | `res/mipmap-*dpi/` | Launcher icon Android (hdpi, mdpi, xhdpi, xxhdpi, xxxhdpi) |
| `launch_background.xml` | `res/drawable*/` | Background splash Android |

### Catatan Assets

> ⚠️ **Tidak ada folder `assets/` di `lib/`.**  
> Belum ada asset seperti logo, font, atau gambar yang dimasukkan ke project.  
> Semua icon menggunakan Material Icons bawaan Flutter.  
> Foto profil user menggunakan NetworkImage dari URL (atau CircleAvatar default).

---

## 16. Dependencies

Semua package dari `pubspec.yaml`:

| Package | Versi | Fungsi |
|---------|-------|--------|
| `flutter` | SDK | Framework UI |
| `cupertino_icons` | ^1.0.8 | Icon set gaya iOS |
| `firebase_core` | ^3.15.2 | Inisialisasi Firebase |
| `firebase_auth` | ^5.7.0 | Autentikasi Firebase (email/password) |
| `cloud_firestore` | ^5.6.12 | Database Firestore NoSQL |
| `firebase_storage` | ^12.4.10 | Firebase Storage untuk upload file |
| `google_sign_in` | ^6.2.1 | Google Sign-In (terdaftar tapi belum dipakai) |
| `flutter_riverpod` | ^3.3.2 | State Management |
| `permission_handler` | ^12.0.3 | Manajemen izin (camera, mic, location, dll) |
| `flutter_test` | SDK | Testing framework |
| `flutter_lints` | ^5.0.0 | Lint rules |

---

## 17. Cara Menambah Fitur

### Contoh: Menambah Halaman Touring

Jika ingin menambah halaman Touring lengkap (CRUD, join, leave), berikut panduan file-file yang harus dibuat/dimodifikasi:

#### File Baru yang Dibuat

| File | Keterangan |
|------|-----------|
| `lib/screens/dashboard/touring/touring_screen.dart` | Halaman daftar touring |
| `lib/screens/dashboard/touring/create_touring_screen.dart` | Halaman buat touring baru |
| `lib/screens/dashboard/touring/touring_detail_screen.dart` | Halaman detail touring + room |
| `lib/providers/touring_provider.dart` | Provider untuk state touring |
| `lib/repositories/touring_repository.dart` | Repository untuk operasi touring |

#### File yang Dimodifikasi

| File | Perubahan |
|------|-----------|
| `lib/screens/dashboard/home/home_screen.dart` | Tambah navigasi ke TouringScreen dari ToolCard "Touring" |
| `lib/screens/dashboard/dashboard_screen.dart` | (Opsional) Tambah tab baru atau navigasi dari Home |
| `lib/providers/providers.dart` | Daftarkan `touringRepositoryProvider`, `touringServiceProvider` |

#### Service

| Method | Service | Keterangan |
|--------|---------|-----------|
| Sudah ada | `FirestoreService` | Method untuk touring, members, messages sudah siap |
| Sudah ada | `StorageService` | Method untuk gallery, dokumen, chat images sudah siap |

#### Model

| Model | Status |
|-------|--------|
| `Touring` | ✅ Sudah ada |
| `TouringMember` | ✅ Sudah ada |
| `TouringStatus` | ✅ Sudah ada |

#### Route

| Route | Keterangan |
|-------|-----------|
| Tidak perlu route baru | Cukup navigasi dari DashboardScreen atau HomeScreen menggunakan `Navigator.push()` |

#### Bottom Navigation

| Perubahan | Keterangan |
|-----------|-----------|
| (Opsional) | Tambah item baru di `_navItems` di `DashboardScreen` |

#### Firestore Collection

| Collection | Status |
|-----------|--------|
| `tourings` | ✅ Sudah ada |
| `tourings/{id}/members` | ✅ Sudah ada |
| `tourings/{id}/messages` | ✅ Sudah ada |

#### Storage

| Path | Status |
|------|--------|
| `gallery/{touringId}/` | ✅ Sudah ada helper |
| `documents/{touringId}/` | ✅ Sudah ada helper |
| `chat/{touringId}/` | ✅ Sudah ada helper |

---

## 18. Cara Mengubah Halaman

### Contoh: Mengubah Halaman Home

Jika ingin mengubah tampilan atau konten HomeScreen:

#### File yang Perlu Diedit

| File | Yang Diubah |
|------|-------------|
| `lib/screens/dashboard/home/home_screen.dart` | Struktur utama HomeScreen (header, section, layout) |

#### Widget yang Terlibat

| Widget | File | Perubahan |
|--------|------|-----------|
| `ToolCard` | `tool_card.dart` | Ubah tampilan icon/title/desain |
| `NotificationCard` | `notification_card.dart` | Ubah tampilan notifikasi |
| `TouringCard` | `touring_card.dart` | Ubah tampilan card touring |

#### Provider yang Terlibat

| Provider | File | Keterangan |
|----------|------|-----------|
| `userDocProvider` | `user_provider.dart` | Data user untuk header (nama, avatar, komunitas) |
| `recentTouringsProvider` | `home_screen.dart` | Data touring terbaru |
| `firestoreServiceProvider` | `providers.dart` | Untuk mengambil data dari Firestore |

#### Repository yang Terlibat

| Repository | File | Keterangan |
|------------|------|-----------|
| `UserRepository` | `user_repository.dart` | Data user dari Firestore |

#### Service yang Terlibat

| Service | File | Method yang Dipakai |
|---------|------|-------------------|
| `FirestoreService` | `firestore_service.dart` | `getRecentTourings()`, `userDocStream()` |

#### Dependency Diagram untuk HomeScreen

```
HomeScreen
  │
  ├── userDocProvider
  │     └── UserRepository.userStream()
  │           └── FirestoreService.userDocStream()
  │                 └── FirebaseFirestore (users/{uid})
  │
  ├── recentTouringsProvider
  │     └── FirestoreService.getRecentTourings()
  │           └── FirebaseFirestore (tourings, orderBy createdAt desc, limit 5)
  │
  ├── ToolCard (widget)
  ├── TouringCard (widget)
  └── NotificationCard (widget)
```

---

## 19. Dependency Diagram

### Dependency Diagram Global

```
                     ┌──────────────────┐
                     │    main.dart     │
                     │  (Entry Point)   │
                     └────────┬─────────┘
                              │
                     ┌────────▼─────────┐
                     │   RouteGuard     │
                     │ (Root Widget)    │
                     └────────┬─────────┘
                              │
              ┌───────────────┼───────────────┐
              │               │               │
     ┌────────▼──────┐  ┌────▼────┐  ┌───────▼───────┐
     │  SplashScreen  │  │  Auth   │  │ DashboardScreen│
     │  (loading)     │  │Navigator│  │ (user login)   │
     └────────────────┘  └────┬────┘  └───────┬───────┘
                              │               │
                    ┌─────────┼─────────┐     ├──────────────┐
                    │         │         │     │              │
             ┌──────▼──┐ ┌───▼───┐     │  ┌──▼───┐   ┌─────▼─────┐
             │LoginScreen│Register│     │  │Home  │   │  Profile  │
             │          │ Screen │     │  │Screen│   │  Screen   │
             └──────────┘ └───────┘     │  └──┬───┘   └─────┬─────┘
                                        │     │              │
                                        │  ┌──┴────────┐  ┌─┴─────────┐
                                        │  │SettingsScreen│ │(Logout)   │
                                        │  └───────────┘  └───────────┘
                                        │
                                        ▼
                          ┌─────────────────────────┐
                          │      Provider Tree       │
                          └─────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                      PROVIDER DEPENDENCY TREE                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  firebaseAuthProvider ──┐                                            │
│                         ├── authServiceProvider ──┐                  │
│  firestoreProvider ─────┘                         │                  │
│                         └── authRepositoryProvider                   │
│                                                   │                 │
│  firestoreProvider ──┐                             ├── authStateProvider
│                      ├── firestoreServiceProvider ──┘     (Stream)   │
│                      │                              │                 │
│                      ├── userRepositoryProvider ──────┐              │
│                      │                              ├── userDocProvider
│                      │                              │    (Stream)    │
│                      │                              └── currentUidProvider│
│                      │                                                   │
│  firebaseStorageProvider ── storageServiceProvider                       │
│                                                                          │
│  firebaseAuthProvider ── authServiceProvider ── authRepositoryProvider   │
│                                                                          │
└──────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                    SCREEN → PROVIDER → SERVICE MAP                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  RouteGuard  →  authStateProvider  →  AuthRepository                │
│                                    →  AuthService                   │
│                                    →  FirebaseAuth                  │
│                                                                      │
│  LoginScreen  →  authRepositoryProvider  →  AuthRepository          │
│                                          →  AuthService              │
│                                          →  FirebaseAuth             │
│                                          →  FirestoreService         │
│                                                                      │
│  RegisterScreen → authRepositoryProvider → AuthRepository           │
│                                          → AuthService               │
│                                          → FirebaseAuth              │
│                                          → FirestoreService          │
│                                                                      │
│  DashboardScreen → userDocProvider → UserRepository                 │
│                                    → FirestoreService                │
│                                    → FirebaseFirestore               │
│                                                                      │
│  HomeScreen → userDocProvider → UserRepository                      │
│             → FirestoreService                                      │
│             → recentTouringsProvider → FirestoreService              │
│                                                                      │
│  ProfileScreen → userDocProvider → UserRepository                   │
│                → userRepositoryProvider → UserRepository            │
│                → authRepositoryProvider → AuthRepository            │
│                                                                      │
│  SettingsScreen → authRepositoryProvider → AuthRepository           │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 20. TODO

### Fitur yang Sudah Ada

| Fitur | Status | File Utama |
|-------|--------|-----------|
| Firebase Initialization | ✅ Selesai | `main.dart` |
| Permission Request (camera, mic, photo, location, notif) | ✅ Selesai | `main.dart` |
| Splash Screen (animasi engine/RPM) | ✅ Selesai | `splash_screen.dart` |
| RouteGuard (auth-based routing) | ✅ Selesai | `route_guard.dart` |
| Login (email/password) | ✅ Selesai | `login_screen.dart` |
| Register (nama, email, password, motor) | ✅ Selesai | `register_screen.dart` |
| Dashboard (bottom nav custom) | ✅ Selesai | `dashboard_screen.dart` |
| Home Screen (header, tools grid 8 item, touring, notif) | ✅ Selesai | `home_screen.dart` |
| Profile Screen (view + edit profil) | ✅ Selesai | `profile_screen.dart` |
| Settings Screen (edit profil, dark mode placeholder, about, privacy, logout) | ✅ Selesai | `settings_screen.dart` |
| User Model + Firestore CRUD | ✅ Selesai | `app_user.dart`, `firestore_service.dart` |
| Touring Model + Firestore CRUD | ✅ Selesai | `touring.dart`, `firestore_service.dart` |
| Touring Subcollection (members, messages) | ✅ Selesai | `firestore_service.dart` |
| Notification CRUD | ✅ Selesai | `firestore_service.dart` |
| Gallery CRUD | ✅ Selesai | `firestore_service.dart` |
| Storage Service (upload, download, delete) | ✅ Selesai | `storage_service.dart` |
| Permission Service (platform-aware) | ✅ Selesai | `permission_service.dart` |
| Google Sign-In package registered | ✅ Terdaftar | `pubspec.yaml` (belum diimplementasi) |

### Fitur yang Belum Dibuat (Phase 2)

| Fitur | Prioritas | Keterangan |
|-------|-----------|-----------|
| Touring Screen (Create, Edit, Delete, Join, Leave) | 🔴 Tinggi | UI untuk CRUD touring |
| Touring Detail + "Touring Room" | 🔴 Tinggi | Halaman detail dengan chat, anggota, status |
| Live Location | 🟡 Sedang | Fitur share lokasi real-time |
| Chat Screen | 🟡 Sedang | UI chat per touring |
| Google Sign-In | 🟡 Sedang | Integrasi login dengan Google |
| Push Notification | 🟡 Sedang | Firebase Cloud Messaging |
| Dark Mode | 🟢 Rendah | Theme switching (placeholder sudah ada) |
| Lupa Password | 🟢 Rendah | Firebase reset email |
| Galeri Screen | 🟢 Rendah | UI untuk melihat foto galeri |
| Playlist Screen | 🟢 Rendah | UI untuk playlist musik |
| SOS Fitur | 🟢 Rendah | Tombol darurat |
| Share Dokumen | 🟢 Rendah | Upload/share dokumen |

### Roadmap

| Phase | Fokus | Status |
|-------|-------|--------|
| **Phase 1** | Fondasi Aplikasi (Auth, Dashboard, Profile, Home, Config) | ✅ **SELESAI** |
| **Phase 2** | Touring (CRUD, Detail, Room, Chat, Anggota) | ⏳ **BELUM** |
| **Phase 3** | Fitur Komunitas (Live Location, Galeri, Playlist, SOS) | ⏳ **BELUM** |
| **Phase 4** | Polish (Dark Mode, Notifikasi Push, Google Sign-In, Performance) | ⏳ **BELUM** |

---

## 21. Catatan Developer

### Arsitektur Project

Project menggunakan **arsitektur berlapis** dengan pola:

```
Screen (UI) → Provider (State) → Repository (Abstraction) → Service (Firebase) → Firebase SDK
```

### Keputusan Arsitektur

1. **Riverpod untuk State Management**
   - Dipilih karena type-safe, testable, dan tidak memerlukan BuildContext untuk membaca state
   - Menggunakan `Provider`, `StreamProvider`, `FutureProvider`

2. **Repository Pattern**
   - Repository menjadi jembatan antara Provider dan Service
   - Memudahkan testing (mock repository)
   - Memisahkan logika bisnis dari service Firebase

3. **Service Layer**
   - Service berinteraksi langsung dengan Firebase SDK
   - `FirestoreService` adalah service terbesar dengan method untuk semua collection
   - `StorageService` generic bisa dipakai untuk berbagai jenis upload

4. **RouteGuard sebagai Root Widget**
   - Bukan menggunakan GoRouter atau Navigator 2.0
   - RouteGuard selalu hidup di widget tree, memantau auth state
   - Auth stack menggunakan nested Navigator agar RouteGuard tetap aktif

5. **Nested Navigator untuk Auth**
   - LoginScreen ↔ RegisterScreen menggunakan Navigator internal
   - DashboardScreen langsung di-mount saat user login

6. **Material 3 Theme**
   - Menggunakan `useMaterial3: true`
   - Warna seed: `#E53935` (merah)
   - Background putih, card dengan bayangan tipis
   - Login/Register menggunakan dark theme terpisah (bukan dari ThemeData utama)

7. **File Lama Tidak Dihapus**
   - `lib/login.dart`, `lib/daftar.dart`, `lib/SplashScreen.dart` adalah file lama
   - Tidak direferensi dari mana pun
   - Sisa untuk referensi jika diperlukan

8. **Konfigurasi Firestore Sentral**
   - Semua nama collection ada di `constants.dart` (`AppConstants`)
   - Semua field name ada di `firestore_fields.dart` (`FirestoreFields`)
   - Mengurangi typo dan inkonsistensi nama field

9. **Permission Handler**
   - Permission diminta di `main.dart` saat startup (camera, mic, photos, location, notif)
   - `PermissionService` di test hanya untuk verifikasi permission names

10. **Konstanta vs Hardcode**
    - Menggunakan `AppConstants` untuk collection names, default values, pagination
    - Menggunakan `FirestoreFields` untuk semua field Firestore
    - Warna masih hardcode di beberapa screen (belum di-theming secara konsisten)

### Catatan Penting

- **Google Sign-In** package sudah terdaftar di `pubspec.yaml` tapi belum diimplementasikan
- **Firebase Security Rules** belum dikonfigurasi di repo (tidak ada file `firebase.rules`)
- **Folder `assets/`** belum ada di project root
- **Dark Mode** hanya placeholder di SettingsScreen
- **Notifikasi di HomeScreen** masih hardcoded (belum real dari Firestore)
- **Tombol-tombol** di HomeScreen (tools, touring, lihat semua) belum memiliki aksi navigasi (`onTap` masih kosong)
- **Lupa Password** di LoginScreen hanya menampilkan SnackBar (belum integrasi reset email)

---

> **Dokumentasi ini dibuat berdasarkan analisis menyeluruh terhadap kode sumber project `wacana_style_tools`.**  
> **Terakhir diperbarui: 2025**

