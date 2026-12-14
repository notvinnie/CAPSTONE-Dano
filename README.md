# Student Evaluation Form

## Project Overview

**Problem.** Schools usually collect feedback on teachers and school events on paper or in open forms. Students hold back honest answers when they think they can be identified, and the same student can submit several ratings for the same teacher or event, which distorts the results.

**Intended users.**
- **Students** rate teachers and school events and leave comments.
- **Teachers, event organizers and school staff** read the average ratings and the individual responses.

**Purpose.** The Student Evaluation Form is a Flutter application where students rate teachers and school events with stars and an optional comment. A student ID check makes sure each student rates each teacher or event only once, while the rating itself is never linked to the student.

## Project Objectives

The application aims to:
- Make it quick for students to evaluate a teacher or event from any device.
- Keep ratings anonymous so students can give honest feedback.
- Prevent duplicate ratings by checking the student ID without storing it.
- Show clear average ratings and individual responses to the people who need them.

## Developer Information

| | |
|---|---|
| **Student Name** | Vinnie Paul T. Dano |
| **Course** | BSIT 3 |
| **Section** | G01 |
| **Workstation** | #09 |

## Features

- **Student ID check** in the format `00-0000-000`. The dashes are added automatically while typing.
- **One rating per student per teacher/event**, enforced by the database.
- **Rated badges:** targets the student already rated are marked with a green check.
- **Star ratings** with half-star support and an optional comment (up to 300 characters).
- **Teachers and Events tabs** with search.
- **Results screen** with two views:
  - *Averages:* response count, average score and a bar per teacher or event, with sorting (highest, lowest, most responses).
  - *Responses:* individual ratings, filterable by star level.
- **Anonymous submissions:** no name, account or student ID is stored with a rating.
- **Dark mode** toggle and animated interface (fade-ins, star burst).
- **Error handling** for failed connections, duplicate ratings and invalid IDs.

## Technology Stack

| Technology | Use |
|---|---|
| Flutter | UI framework |
| Dart | Programming language |
| Cloud Firestore (REST API) | Database for ratings |
| `http` package | Sends requests to the Firestore REST API |
| `crypto` package | SHA-256 hashing for the student ID check |
| Material Design | UI components |

State management uses Flutter's built-in `setState`. No Firebase SDK or login service is used.

## Installation and Setup Instructions

1. **Clone the repository**
   ```
   git clone https://github.com/notvinnie/CAPSTONE-Dano.git
   cd CAPSTONE-Dano/capstone_dano
   ```
2. **Install dependencies**
   ```
   flutter pub get
   ```
3. **Configure the database.** The app is already pointed at the Firebase project `capstone-dano` (Cloud Firestore, collection `ratings`).
   To use your own Firebase project instead, create a Firestore database and change `_projectId` in `lib/data/rating_service.dart`.
4. **Set the Firestore security rules** (Firebase console > Firestore Database > Rules). The app does not log in, so these rules protect the data. Ratings can be read and created, but never edited or deleted:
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
5. **Run the tests** (optional)
   ```
   flutter test
   ```
6. **Run the app**
   ```
   flutter run
   ```
   To run in a browser: `flutter run -d chrome`.

## Screenshots

> Add your own screenshots to `capstone_dano/docs/screenshots/` using the file names below.

| Screen | Screenshot |
|---|---|
| Home Screen | ![Home](capstone_dano/docs/screenshots/home.png) |
| Student ID Screen | ![Student ID](capstone_dano/docs/screenshots/student-id.png) |
| Teachers and Events (with Rated badges) | ![Targets](capstone_dano/docs/screenshots/targets.png) |
| Rating Form | ![Rate](capstone_dano/docs/screenshots/rate.png) |
| Thank You Screen | ![Thank you](capstone_dano/docs/screenshots/thank-you.png) |
| Results: Averages | ![Averages](capstone_dano/docs/screenshots/results-averages.png) |
| Results: Responses | ![Responses](capstone_dano/docs/screenshots/results-responses.png) |
| Dark Mode | ![Dark mode](capstone_dano/docs/screenshots/dark-mode.png) |

Login, profile and administrative screens are not part of this application.

## Application Architecture

### Navigation flow

```
Home -> Student ID -> Teachers/Events -> Preview -> Rate -> Thank You
  |                        ^                                   |
  |                        +-----------------------------------+
  +-> Results (Averages | Responses)
```

### Project structure (inside the `capstone_dano/` folder)

```
lib/
  main.dart                  App entry point (FeedbackApp)
  models/                    Rating, Target
  data/
    rating_service.dart      Firestore REST calls
    student_id.dart          ID format check and hashing
    targets_data.dart        List of teachers and events
  screens/                   Home, StudentId, Targets, Rate, ThankYou, Results
  widgets/                   Reusable UI (cards, panels, star rating, charts)
```

### Database structure

Collection `ratings`. The document ID is a 64-character hash, not a random ID.

| Field | Type | Description |
|---|---|---|
| `target` | string | Teacher or event name |
| `stars` | number | 0.5 to 5 |
| `comment` | string | Optional, up to 300 characters |
| `createdAt` | timestamp | Date only, no time of day |

### How the student ID check works

1. The student types their ID once. It is kept in memory only and is never saved on the device or in the database.
2. For each teacher/event, the app builds a one-way SHA-256 hash from `secret + student ID + target name`.
3. That hash is used as the Firestore **document ID** (`ratings/<hash>`).
4. If the same student rates the same target again, the hash is identical, Firestore answers `409 ALREADY_EXISTS`, and the app shows "You already rated this." The check and the save happen in one step, so two devices cannot sneak in two ratings.
5. The Teachers/Events screen asks Firestore (`batchGet`) which of the student's hashes already exist and marks those cards as **Rated**.

### API integration

The app calls the Firestore REST API directly:

| Action | Request |
|---|---|
| Submit rating | `POST .../ratings?documentId=<hash>` |
| Check which targets are rated | `POST .../documents:batchGet` |
| Load all ratings for Results | `GET .../ratings?orderBy=createdAt` (paginated) |

## Known Limitations

- **Anonymity is practical, not absolute.** The hash secret (`_pepper` in `lib/data/student_id.dart`) ships inside the app. Someone with the app code and a list of student IDs could test whether a specific student rated a specific teacher or event.
- **The ID is not verified against a school roster.** Any ID in the correct format is accepted, so a student could type someone else's ID.
- **Comments are free text.** A student who writes their name in a comment can be identified.
- **No login and no admin dashboard.** Results are readable by anyone who opens the app, and ratings cannot be edited or deleted from it.
- **Teachers and events are a fixed list** in `lib/data/targets_data.dart`, not loaded from the database.
- **Ratings submitted before the ID check was added** are not covered by the duplicate check.
- Only raw average ratings are shown, with no charts over time or reports.

## Future Improvements

- Add a small backend (for example Cloud Functions) that holds the hash secret and checks IDs, so the secret is no longer inside the app.
- Verify student IDs against an official class roster.
- Add Firebase Authentication and an admin dashboard for teachers and staff, with restricted access to results.
- Manage teachers and events from the database instead of the code.
- Evaluate more than one criteria per teacher (for example clarity, punctuality, helpfulness).
- Export reports (PDF or spreadsheet) and add trend charts per semester.
- Add multi-language support.