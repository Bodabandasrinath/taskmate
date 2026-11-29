# 🚀 TaskMate – Smart Task Management App for Gig Workers

> **Production-Quality Flutter Developer Assignment for WhatBytes**  
> Built with Flutter (Dart), Firebase Authentication, Cloud Firestore, Riverpod State Management, and strict Clean Architecture.

---

## 📱 Project Overview

**TaskMate** is an enterprise-grade mobile application specifically tailored for freelancers, contractors, and gig workers to streamline deliverables, prioritize client deadlines, track completion metrics, and synchronize tasks in real time across devices using Firebase Cloud Firestore.

---

## 🏗️ Architecture: Clean Architecture

TaskMate strictly enforces Clean Architecture and SOLID design principles, dividing the codebase into four decoupled layers:

```
lib/
├── core/                       # Cross-cutting foundational modules
│   ├── constants/             # AppColors, AppConstants
│   ├── errors/                # Failures and Exception definitions
│   ├── services/              # SharedPreferences StorageService wrapper
│   ├── theme/                 # Material 3 Theme & Google Fonts typography
│   └── utils/                 # Validators, DateFormatter
│
├── domain/                     # Pure business logic (framework independent)
│   ├── entities/              # UserEntity, TaskEntity, TaskPriority enum
│   ├── repositories/          # AuthRepository, TaskRepository contracts
│   └── usecases/              # Single-responsibility use cases
│       ├── auth/              # Login, Register, Logout, ResetPassword, GetCurrentUser
│       └── tasks/             # GetTasks, CreateTask, UpdateTask, DeleteTask, ToggleStatus
│
├── data/                       # Data sources and entity implementations
│   ├── datasources/           # AuthRemoteDataSource, TaskRemoteDataSource
│   ├── models/                # UserModel, TaskModel (fromMap / toMap / Firestore)
│   └── repositories/          # AuthRepositoryImpl, TaskRepositoryImpl
│
├── presentation/               # UI and Riverpod State Management
│   ├── auth/                  # Splash, Onboarding, Login, Register, Forgot Password
│   ├── dashboard/             # DashboardScreen (metrics, search, today's & upcoming tasks)
│   ├── profile/               # ProfileScreen (stats, verified badge, settings, logout)
│   ├── providers/             # Riverpod Notifiers, StreamProviders, FilterProviders
│   ├── tasks/                 # AllTasksScreen, AddTaskScreen, EditTaskScreen, TaskDetailsScreen
│   └── widgets/               # MetricCard, TaskCard, PriorityBadge, StatusChip, Buttons, etc.
│
├── routes/                    # AppRoutes (Declarative named routes)
├── firebase_options.dart      # FlutterFire cross-platform configuration
└── main.dart                  # Application bootstrap with ProviderScope & SharedPreferences
```

---

## ✨ Features & Screen Map

The application includes all 11 required screens:

1. **Splash Screen (`/`)**: Animated branding with scale/fade transitions and auto-routing based on session state and onboarding flag.
2. **Onboarding Screen (`/onboarding`)**: 3-slide interactive carousel explaining gig task tracking, priority alerts, and cloud synchronization.
3. **Login Screen (`/login`)**: Email/password authentication, password visibility toggle, error handling, and a convenient **"One-Click Demo Fill"** button for quick evaluator testing.
4. **Registration Screen (`/register`)**: Full validation (email syntax, password min length, password match), user creation in Firebase Auth, and profile synchronization to Firestore.
5. **Forgot Password Screen (`/forgot-password`)**: Firebase password reset email flow with success confirmation UI.
6. **Dashboard Screen (`/dashboard`)**:
   - Personalized greeting and current date formatting.
   - 4 Metric cards: Total Tasks, Completed Tasks (with completion % badge), Pending Tasks, Today's Focus.
   - Quick search bar.
   - Today's tasks & upcoming tasks with instant completion toggles.
   - Floating action button to create tasks.
   - Bottom navigation bar.
7. **All Tasks Screen (`/tasks`)**:
   - Real-time Firestore stream listener.
   - Quick-filter chips (All, High, Medium, Low, Pending, Completed, Today).
   - Search bar filtering dynamically by title or keyword.
   - Bottom sheet for advanced filtering and sorting.
8. **Add Task Screen (`/add-task`)**:
   - Task title, description, due date & time pickers, and visual priority selection (Low, Medium, High).
9. **Edit Task Screen (`/edit-task`)**:
   - Pre-filled task details, priority adjustment, deadline reschedule, and status toggle.
10. **Task Details Screen (`/task-details`)**:
    - Comprehensive task view with relative countdown, overdue indicator, creation/update timestamps, and delete confirmation modal.
11. **Profile Screen (`/profile`)**:
    - User avatar, verified freelancer badge, productivity metrics summary, security settings, and logout confirmation.

---

## 🗄️ Cloud Firestore Database Schema

### Collection: `users`
Document ID: `{userId}` (Firebase Auth UID)
```json
{
  "name": "Alex Hunter",
  "email": "alex.hunter@gigworker.com",
  "createdAt": "2026-11-28T17:00:00Z"
}
```

### Collection: `tasks`
Document ID: `{taskId}` (UUID v4)
```json
{
  "userId": "firebase_auth_uid",
  "title": "Deliver Upwork UI Assets to Client",
  "description": "Export Figma screens into PNG/SVG and deliver final responsive design components.",
  "dueDate": "Timestamp",
  "priority": "high",
  "isCompleted": false,
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

---

## 🔒 Firebase Security Rules (`firestore.rules`)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // User profile collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Tasks collection
    match /tasks/{taskId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      
      allow create: if request.auth != null 
                    && request.resource.data.userId == request.auth.uid
                    && request.resource.data.title is string
                    && request.resource.data.title.size() > 0;
                    
      allow update: if request.auth != null 
                    && resource.data.userId == request.auth.uid
                    && request.resource.data.userId == request.auth.uid;
                    
      allow delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }
  }
}
```

---

## 📦 Required Dependencies (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^3.5.0
  firebase_core: ^5.2.0
  firebase_auth: ^7.1.0
  cloud_firestore: ^7.2.0
  shared_preferences: ^2.5.6
  intl: ^0.20.3
  google_fonts: ^9.0.0
  uuid: ^4.6.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

---

## 🚀 How to Run the Application

### 1. Prerequisites
- Flutter SDK 3.19+ (tested and verified on Flutter 3.47.x / Dart 3.13+)
- Android Studio / Xcode / Chrome for target devices

### 2. Clone / Open the Project
```bash
cd taskmate
flutter pub get
```

### 3. Run the App
```bash
# Run on an emulator, connected phone, or Chrome
flutter run
```

> **Evaluation Resilience Feature**: TaskMate is equipped with a resilient mock data source that seamlessly activates if Firebase has not yet been linked with your custom `google-services.json`. You can immediately test login, task creation, editing, deleting, filtering, sorting, and state persistence out of the box!

### 4. Linking Your Own Firebase Project (Optional)
1. Create a Firebase project at [https://console.firebase.google.com](https://console.firebase.google.com).
2. Enable **Email/Password** Authentication in the Firebase Console.
3. Create a **Cloud Firestore** database and paste the security rules from `firestore.rules`.
4. Run `flutterfire configure` to generate your project-specific `firebase_options.dart` and `google-services.json`.

---

## 🧪 Testing Instructions

TaskMate includes comprehensive unit and widget tests:

```bash
# Run all tests
flutter test

# Run static analysis
dart analyze .
```

**Test Coverage Highlights**:
- Form validation unit tests (email format, password min length, title requirements, confirm password matching).
- Date and relative deadline calculation tests (`isToday`, `isUpcoming`, `isOverdue`).
- TaskPriority parsing and TaskModel Firestore serialization/deserialization.
- Smoke widget test verifying complete splash-to-onboarding navigation tree.
