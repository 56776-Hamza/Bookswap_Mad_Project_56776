# 📚 BookSwap - Project Context & State

**Note to AI Assistant:** Read this file carefully when starting a new chat session to instantly regain full context of the BookSwap project without needing chat history.

---

## 🏗️ Project Architecture & Tech Stack
- **Framework:** Flutter (Cross-platform: Web, Windows, Android, iOS)
- **State Management:** `provider` (App-wide state for Books, Auth, Theme)
- **Routing:** `go_router` (Declarative named routing, path parameters)
- **Local Persistence:** `shared_preferences` (acting as a local JSON NoSQL database via `DatabaseService`)
- **UI Design:** Material 3, custom aesthetic theme (Glassmorphism, rounded corners), fully responsive.

## ✨ Implemented Features
1. **Authentication (Login & Signup):**
   - Fully functional local mock authentication.
   - Form validation, password visibility toggles, duplicate email checks.
   - Bypasses onboarding if already logged in.
2. **Book Catalog:**
   - 50+ diverse books across 10 categories (Fiction, Self Help, Programming, Sci-Fi, etc.).
   - Covers are dynamically fetched using the **OpenLibrary Cover API** via ISBN.
3. **Core Navigation (7 Patterns Completed):**
   - Named routes (`GoRouter`)
   - BottomAppBar with Notch & Floating Action Button
   - Hero Shared-Tag Animations (Book cover transitions)
   - TabBar & TabBarView (Incoming/Outgoing swap requests)
   - Side Navigation Drawer
   - Return Data Flow (passing data back from Edit Profile screen)
4. **Local Database (`DatabaseService`):**
   - Persists all states: Wishlists, Users, Book Catalog, Theme Mode (Dark/Light), Chat Messages, and Swap Requests.
5. **Manual Book Registration:**
   - Users can manually list books using preset real covers or custom image URLs.

## 📁 Key File Structure
- `lib/core/database/database_service.dart`: The core local NoSQL database engine.
- `lib/providers/`: Contains `auth_provider.dart`, `book_provider.dart`, `theme_provider.dart`.
- `lib/router/app_router.dart`: Centralized `GoRouter` configuration.
- `lib/screens/`: Contains all UI screens (`login_screen.dart`, `signup_screen.dart`, `explore_screen.dart`, etc.).
- `launch_bookswap.bat` & `install_bookswap.ps1`: 1-Click execution and build scripts.

## 🚀 Execution Commands
- **Run on Web (Chrome):** `flutter run -d chrome --web-port=8080`
- **Run on Windows:** `flutter run -d windows`
- **Analyze Code:** `flutter analyze`

## 🤖 AI Operational Rules for this Project
1. **Zero Data Loss:** Never use shell commands (`sed`, `cat >`, etc.) to edit files. Only use built-in IDE modification tools.
2. **Continuous Deployment:** Every time a new feature, file, or fix is made, **automatically stage, commit, and push it to GitHub** (`git add .`, `git commit`, `git push origin main`) without asking the user to remind you.
3. **No Overflows:** Ensure all layouts use proper constraints (`Expanded`, `Flexible`, `SingleChildScrollView`) to prevent pixel overflows.

---
*Status: Clean, 0 lint issues, fully synced to GitHub repository.*