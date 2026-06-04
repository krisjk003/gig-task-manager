# Gig Task Manager

A Flutter-based Task Management Application built as part of the Flutter Developer Intern Assignment.

The application allows users to securely manage their daily tasks with Firebase Authentication and Cloud Firestore integration. Users can create, update, delete, filter, and track tasks through a clean and responsive interface built using Flutter and Riverpod following Clean Architecture principles.

---

## Features

### Authentication
- User Registration using Email & Password
- User Login using Email & Password
- Firebase Authentication Integration
- Error Handling for Invalid Credentials

### Task Management
- Create New Tasks
- Edit Existing Tasks
- Delete Tasks
- View All Tasks
- Mark Tasks as Complete / Incomplete

### Task Properties
Each task contains:
- Title
- Description
- Due Date
- Priority (Low, Medium, High)
- Completion Status

### Task Filtering
- Filter by Priority
- Filter by Completion Status
- Tasks Sorted by Due Date

### User Experience
- Clean and Modern UI
- Material Design
- Responsive Layout
- Smooth Navigation

---

## Architecture

This project follows **Clean Architecture** with **Riverpod** for state management.

### Project Structure

```text
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── router/
│   ├── theme/
│   └── widgets/
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── tasks/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── profile/
│
└── main.dart
```

---

## Tech Stack

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Riverpod
- Clean Architecture

---

## How It Works

1. User registers or logs in using email and password.
2. Authentication is handled using Firebase Authentication.
3. Users can create tasks by providing:
   - Title
   - Description
   - Due Date
   - Priority
4. Tasks are stored in Cloud Firestore.
5. Users can:
   - Edit tasks
   - Delete tasks
   - Mark tasks as completed
6. Tasks can be filtered based on:
   - Priority
   - Completion Status
7. Tasks are automatically displayed in due-date order.

---

## Getting Started

### Prerequisites

- Flutter SDK
- Firebase Project
- Android Studio / VS Code


## Firebase Configuration

This project uses:

- Firebase Authentication
- Cloud Firestore

Ensure Firebase is configured properly before running the application.

---

## Assignment Requirements Covered

- Firebase Authentication
- CRUD Operations
- Task Completion Status
- Task Filtering
- Due Date Sorting
- Clean Architecture
- Riverpod State Management
- Responsive UI

---

## Author

Jyothish Kumar

Flutter Developer Intern Assignment Submission
