# capstone_dano

# Project title

Student Evaluation Form

## Name

Vinnie Paul T. Dano
Workstation #09

## Project Description

A Student Feedback / Evaluation Form that allows students to anonymously submit ratings and comments about a teacher or event. A student ID check makes sure each student can rate each teacher or event only once, without the rating being linked to the student.

The system allows users to:
- Enter a student ID so the app can tell which teachers and events they already rated.
- Fill out an evaluation form using star ratings (half stars supported).
- Submit comments and feedback anonymously.
- View the average ratings and individual responses submitted by students.

## Core Features

- Star-based rating system.
- Anonymous feedback submission.
- Comment submission.
- Average rating display.
- One rating per student per teacher/event (student ID check).
- Search, Teacher/Event tabs, sorting and star filters.
- Dark mode toggle.

## How the student ID check works

1. The student types their ID once. It is kept in memory only and never saved on the device or in the database.
2. For every teacher/event, the app builds a one-way SHA-256 hash from `secret + student ID + target name`.
3. That hash is used as the Firestore **document ID** of the rating (`ratings/<hash>`).
4. If the same student rates the same target again, the hash is identical, Firestore answers `409 ALREADY_EXISTS`, and the app shows "You already rated this."
5. The Teachers/Events screen asks Firestore (`batchGet`) which of the student's hashes exist and marks those cards as **Rated**.

The rating document only contains `target`, `stars`, `comment` and `createdAt`. There is no student ID, no hash field and no device ID inside it. `createdAt` stores only the date, not the time, so a rating cannot be matched to the moment someone was seen using the app.

### Limits of the anonymity (be honest about these in your defense)

- The hash secret (`_pepper` in `lib/data/student_id.dart`) ships inside the app. Someone with the app code and a list of student IDs could recompute hashes and test whether a given student rated a given target. A fully private design needs a small backend that holds the secret.
- Comments are free text. A student who writes their name in a comment is identifiable.
- Anyone who reads the database can see how many ratings exist, but not who made them.

## Firestore security rules

The app talks to Firestore over its REST API without logging in, so the database rules are what protect the data. Use rules like these (Firebase console > Firestore > Rules):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /ratings/{id} {
      allow read: if true;
      allow create: if request.resource.data.keys().hasOnly(['target', 'stars', 'comment', 'createdAt'])
                    && request.resource.data.stars >= 0.5
                    && request.resource.data.stars <= 5
                    && request.resource.data.comment.size() <= 300;
      allow update, delete: if false;
    }
  }
}
```

Ratings can be read and created but never edited or deleted from the app.

## Project Scope

- Teachers and events share one evaluation form (stars + optional comment).
- Anonymous submissions only; the student ID is used only to prevent duplicates and is never stored.
- No admin dashboard. Ratings cannot be edited or deleted from the app.
- Displays raw average ratings only.

## Running the project

```
flutter pub get
flutter test
flutter run
```

Student ID format is `00-0000-000` (2 digits, 4 digits, 3 digits). The dashes are added automatically while typing. To change the format, edit `_format` in `lib/data/student_id.dart` and `_IdFormatter` in `lib/screens/student_id_screen.dart`.
