# BookSwap Mobile & Web Application

BookSwap is a cross-platform Flutter application designed to facilitate peer-to-peer book swapping. It features user authentication, a live book marketplace, swap request management, dynamic user profile integration, and an **Admin Activity Monitor Panel**.

---

## 🌟 Key Features

### 1. **Dynamic User Profiles**
* Dynamic displaying of logged-in user details (`user.email`) in the side navigation drawer header and profile screen.
* User account data persists across sessions using `SharedPreferences`.

### 2. **Admin Panel Monitor (`/admin-panel`)**
* Real-time dashboard displaying platform metrics:
  * **Total Registered Users**
  * **Active Book Listings**
  * **Total Swap Requests**
* Live activity feeds detailing user registrations, listed books, and pending/approved swap requests.

### 3. **Book Swapping Marketplace**
* Browse books with responsive card layouts.
* Request book swaps and track status (Pending, Accepted, Declined).
* Add new book listings with capitalized form inputs and standard floating labels.

### 4. **Cross-Platform Compatibility**
* Full support for **Android Mobile Devices** and **Web Browsers (Chrome)**.

---

## 🚀 How to Run the App

### Web (Browser)
```bash
flutter run -d chrome
```

### Android APK Build
```bash
flutter build apk
```
*The compiled APK file is located at `build/app/outputs/flutter-apk/app-release.apk`.*

---

## 📂 Project Structure

```
lib/
├── core/
│   └── database/        # DatabaseService with cross-platform local storage
├── models/              # User, Book, and SwapRequest models
├── providers/           # AuthProvider & state management
├── router/              # AppRouter navigation mappings
└── screens/             # UI Screens (Admin Panel, Profile, Main Navigation, etc.)
```

---
*Created for BookSwap MAD Project.*
