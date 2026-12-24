# F!en

F!en is a Lost & Found application. People post items they lost or found, the application suggests possible matches between the posts, and the two users talk in a chat and confirm the return of the item.

The repository contains a Flutter application (Android and Windows), a Spring Boot backend and a PostgreSQL database.

## Features

- **Accounts:** register with an email or a phone number, and log in with either one.
- **Posts:** create, edit and delete Lost and Found posts, with an optional photo.
- **Sensitive items:** photos are blocked for documents and IDs.
- **Matching:** every new post is compared with posts of the opposite type. Both owners get a notification.
- **Return:** both owners confirm the match, the finder confirms the handover, and the owner confirms receipt.
- **Browse:** search, and filter by category, governorate, city and date.
- **Chat:** one-to-one messages with sent, delivered and seen status.
- **Notifications:** new matches, new messages and each step of the return, inside the application.
- **Admin dashboard:** statistics, users and posts.
- **Settings:** Arabic and English, light and dark themes.

## Built with

| Part | Technology |
|---|---|
| Application | Flutter, Riverpod, go_router |
| Backend | Java 17, Spring Boot 4.1.2, Spring Security, Spring Data JPA |
| Database | PostgreSQL 19, Flyway |

## Project structure

```text
Fien/
├── lib/          Flutter application
│   ├── core/         network, routing and theme
│   ├── features/     auth, posts, matches, chat, notifications, admin...
│   ├── l10n/         Arabic and English texts
│   └── shared/       shared widgets and providers
├── test/         Flutter tests
├── backend/      Spring Boot REST API
├── database/     database structure
├── docs/         project documentation and diagrams
├── android/      Android project
└── windows/      Windows project
```

## Getting started

### Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer
- Java JDK 17 or newer
- PostgreSQL 19
- For Android: the Android SDK
- For Windows: Visual Studio with the "Desktop development with C++" workload

The commands below are for PowerShell on Windows.

> The Windows build fails if the project path contains `!`. Use a simple path such as `C:\projects\Fien`.

### 1. Get the code

```powershell
git clone https://github.com/Reham-Mohamed-Anwar/Fien.git
cd Fien
```

### 2. Create the database

Run these commands from the project folder. If PowerShell does not find `createdb` or `psql`, add the `bin` folder of PostgreSQL to your `PATH`.

```powershell
createdb -U postgres fien_db
psql -U postgres -d fien_db -f database/schema_after_update.sql
psql -U postgres -d fien_db -c "INSERT INTO categories (category_name) VALUES ('Electronics'), ('Documents'), ('Bags'), ('Clothing'), ('Keys'), ('Accessories');"
```

Use `schema_after_update.sql`. The older `schema.sql` does not work with the current backend.

### 3. Configure the backend

Create the file `backend/application-local.properties`. Git ignores this file, so your password stays on your computer.

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/fien_db
spring.datasource.username=postgres
spring.datasource.password=YOUR_POSTGRES_PASSWORD

# Needed for a database created from schema_after_update.sql
spring.flyway.baseline-on-migrate=true
spring.flyway.baseline-version=0

# Creates the first admin. Remove these four lines after the first start.
app.admin.bootstrap.enabled=true
app.admin.bootstrap.name=Admin
app.admin.bootstrap.email=YOUR_ADMIN_EMAIL
app.admin.bootstrap.password=YOUR_ADMIN_PASSWORD
```

After the first successful start, remove the four `app.admin.bootstrap` lines. The backend does not start again while they are there.

### 4. Start the backend

```powershell
cd backend
.\mvnw.cmd spring-boot:run
```

The API runs on `http://localhost:8080`. On the first start, Flyway completes the database structure and adds the governorates and cities. Keep this window open.

### 5. Start the application

Open a second PowerShell window in the project folder.

**Windows**

```powershell
flutter pub get
flutter run -d windows
```

**Android phone**

Turn on USB debugging, connect the phone, then run:

```powershell
flutter pub get
adb reverse tcp:8080 tcp:8080
flutter run --dart-define=API_BASE_URL=http://localhost:8080
```

Run `adb reverse` again each time you reconnect the phone.

## Tests

```powershell
flutter test
```

```powershell
cd backend
.\mvnw.cmd test
```

The backend tests use an in-memory database, so they do not touch your data.

## How matching works

Each pair of posts gets a score from 0 to 100. The two posts must have the same category, or one of them must be in the category Other.

| Factor | Weight |
|---|---|
| Title | 35% |
| Description | 30% |
| Location | 25% |
| Date | 10% |

A score of 80 or more is a strong match, and 50 or more is a possible match. Lower scores are ignored. The engine compares words, places and dates with fixed rules; it does not use a trained model. A match is only a suggestion, so the two users always confirm it themselves.

## Documentation

- [Project documentation (PDF)](docs/F%21EN_DOCUMENTATION_v4.pdf): requirements, use cases, data dictionary and states
- [Use case diagram](docs/diagrams/F%21EN_USECASE_v4.png)
- [Class diagram](docs/diagrams/F%21EN_CLASSDIAGRAM_v4.png)
- [Entity relationship diagram](docs/diagrams/F%21EN_ERD_v4.png)
- State diagrams: [post](docs/diagrams/F%21EN_STATEDIAGRAM_POST_v4.png), [matching and return](docs/diagrams/F%21EN_STATEDIAGRAM_MATCHING_RETURN_v4.png)
- [API contracts](backend/API_CONTRACTS.md) and [API conventions](backend/API_CONVENTIONS.md)
- [UI design on Figma](https://www.figma.com/design/LFnH4AgZwc27FDxjscHp8z/Untitled?node-id=0-1)

## Not available yet

- Reporting a post or a user, and reviewing reports
- Admin actions on users and posts (the dashboard only shows them)
- Sharing a post, and ordering posts by likes
- Push notifications when the application is closed
- Verifying an email or a phone number with a code
