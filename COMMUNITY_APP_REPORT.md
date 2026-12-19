# Community App implementation report

## Overview

Community App is a Flutter application for administering community membership, donations, and expenses. A separate Python FastAPI service connects to Microsoft SQL Server through pyodbc. The normal UI flow reaches the dashboard after successful registration. Account login, member management, financial persistence, and reporting are at different stages of implementation.

| Capability | Current implementation |
| --- | --- |
| Administrator and community registration | Flutter submits to FastAPI. The backend inserts both rows in one SQL transaction. |
| Account login | Flutter validates the form and shows a message about pending integration. There is no login API or server session. |
| Member retrieval | FastAPI reads active members and Flutter defines a client method. The screens read an initially empty in-memory list that the client method never populates. |
| Member creation | Form and confirmation dialog exist. The insertion is commented out. |
| Member editing and removal | The detail screen mutates in-memory objects and lists. |
| Donations and expenses | Forms, running totals, and transaction history use in-memory state. The normal donation flow requires a member, so the unwired member list blocks donation entry on a fresh launch. |
| Reports | Weekly and Yearly controls change the selected appearance. Report data and aggregation are pending. |
| PIN | Local creation, change, and removal persist through SharedPreferences. Startup always opens Welcome. |

## Repository map

| Location | Role |
| --- | --- |
| `community_app/lib/main.dart` | Flutter entry point and shared Material theme. An unused starter counter widget remains in the file. |
| `community_app/lib/Screens/` | All 16 screen files. Screens use widget-local state and navigate with `Navigator` and `MaterialPageRoute`. |
| `community_app/lib/Models/` | Seven files covering domain objects, shared lists, dashboard totals, and local PIN preferences. |
| `community_app/lib/Services/api_service.dart` | JSON HTTP client with registration and member retrieval methods. |
| `community_app/pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` | Package metadata, dependency constraints and resolved versions, and lint configuration. The manifest declares version `1.0.0+1` and Dart `^3.13.3`. |
| `community_app/android/` | Gradle configuration, Kotlin Flutter activity, Android manifests, launch resources, and icons. Java and Kotlin target 17. Release configuration uses debug signing. |
| `community_app/windows/` | CMake configuration, native C++ window and Flutter runner, resources, and generated plugin registration. |
| `community_app/web/` | HTML bootstrap, web app manifest, favicon, and standard and maskable icons. |
| `community_app/test/widget_test.dart` | Widget test that pumps `MyApp`, advances through the splash delay, and checks the Welcome title and buttons. |
| `community_app/README.md`, `build_log.txt`, `.metadata` | Flutter starter documentation and project metadata, plus a historical build log that records a native asset build failure. |
| `community_backend/main.py` | FastAPI application and all application-defined routes. |
| `community_backend/database.py` | SQL Server connection factory. |
| `community_backend/test_database.py` | Manual connection script that selects and prints members. It requires a configured database and has no automated assertions. |

The checked-in platform scaffolding covers Android, Windows, and web. The Dart code uses `http` for network calls and `shared_preferences` for PIN storage. The manifest declares `sqflite` and `path`, and the application source contains no SQLite repository, schema, or persistence calls.

## Frontend screens

All file names below are relative to `community_app/lib/Screens/`.

| File | Behavior and current limits |
| --- | --- |
| `SplashScreen.dart` | Shows the Community App logo and title. After two seconds, replaces itself with Welcome if still mounted. `main()` loads the PIN before launching `MyApp`, and the splash route always goes to Welcome. |
| `WelcomeScreen.dart` | Provides Login and Register entry points. |
| `LoginScreen.dart` | Requires a valid-looking email and a nonempty password. Supports password visibility, form submission from the keyboard, and navigation to Register. Valid submission displays a pending-integration message. |
| `RegistrationScreen.dart` | Collects administrator name, email, community name, password, and password confirmation. Checks required fields, email format, an eight-character password minimum, and confirmation. Sends the first four values to the API. Success replaces the registration route with Home, and returned API errors appear in a snackbar. |
| `Home_Screen.dart` | Shows member count, total donations, total expenses, and available balance. Quick actions open the three entry forms. Bottom navigation opens Members and Records, and the settings icon opens Settings. Rebuilds when a pushed page returns. |
| `MembersScreen.dart` | Renders the global member list with name and phone. Search is case-insensitive and matches the start of the name. The add button opens the member form, and tapping a row opens details. Returning from either resets the displayed list to the global list. |
| `AddMemberScreen.dart` | Collects full name, phone, and expected monthly donation. Uses `int.parse`, clears the fields, and displays success even though the insertion is commented out. There is no member write request. |
| `MemberDetailsScreen.dart` | Shows profile fields and local donation history ordered oldest first, with month and year labels. Supports editing the member, editing or removing an individual donation, and removing the member after confirmation. Removing a member also removes their local donations and subtracts them from the totals. Links donations by object identity. |
| `AddDonationScreen.dart` | Reads the member dropdown from the global list. Requires a selected member and a positive whole-number amount. The date defaults to today and uses a 2000–2040 date picker range. Saving appends a local donation, raises total donations and balance, and clears member and amount. |
| `AddExpenseScreen.dart` | Takes recipient, amount, date, and optional notes. The date defaults to today and uses the same picker range. Saving appends a local expense, increases total expenses, decreases balance, and clears the text fields. The condition compares the expense with total donations. |
| `TransactionScreen.dart` | `TransactionsScreen` combines local donations and expenses. Supports All, Donations, and Expenses filters and sorts newest first. Shows member names on donation rows and a generic Expense title on expense rows. Recipient and notes are stored on the expense object but omitted from this view. |
| `Settings.dart` | Opens Reports, handles PIN creation, change, and removal, shows About, and clears the route stack back to Welcome on Logout. PIN removal requires the current PIN. Logout only changes routes, so global data and PIN preferences remain in the same process. |
| `PinScreen.dart` | Has create, change, and login modes. Create and change require matching values of at least four characters. Change requires the current PIN. The numeric keyboard hint does not enforce digits. Login mode verifies the local value and shows a message, and no normal route opens this mode. |
| `ReportScreen.dart` | Opens the Donation Report and Expense Report screens from Settings. |
| `DonationReportScreen.dart` | Defaults to Weekly and lets the user select Yearly. The selection changes styling only. |
| `ExpenseReportScreen.dart` | Provides the same period selection for expenses, with no calculation or report output. |

## Models and ownership of data

| Model file | Data and lifetime |
| --- | --- |
| `Admin.dart` | Administrator ID, full name, and email with snake-case JSON decoding. Registration currently consumes a success message, so the UI does not instantiate an administrator from the response. |
| `Community.dart` | Community ID, administrator ID, and community name with JSON decoding. No active UI flow loads it. |
| `Member.dart` | Member ID, name, expected donation as an integer, phone, and active flag as a Boolean. `Member.fromJson` reads API member fields and ignores `created_at`. `Members` is a global, initially empty list. |
| `Donation.dart` | A member object reference, integer amount, and date. The shared `donations` list starts empty. |
| `Expense.dart` | Recipient, integer amount, date, and optional purpose. The shared `expenses` list starts empty. |
| `CommunityData.dart` | A singleton-like `Communitydata.data` object starts with zero total donations, expenses, and balance. Screen actions increment or decrement totals directly. |
| `AppSecurity.dart` | Loads, saves, and removes a string under the `app_pin` preference key and mirrors it in a static field. This PIN belongs to the local app settings. |

SQL Server stores the administrator and community records created through registration. The member endpoint reads SQL rows. Flutter's members, donations, expenses, and totals live in process memory, so they reset on a full restart and have no association with a loaded community. The local PIN is the only user setting persisted by the Flutter code.

## Backend API

`community_backend/main.py` creates a default `FastAPI()` instance. The three application routes use synchronous handlers. Importing the app also exposed the default `/openapi.json`, `/docs`, `/docs/oauth2-redirect`, and `/redoc` routes.

| Method and path | Request | Success response | Errors and implementation |
| --- | --- | --- | --- |
| `GET /` | No parameters or body | HTTP 200 with `{"message": "Welcome to the Community Backend!"}` | Returns a static response without querying SQL Server. |
| `GET /members` | No parameters or body | HTTP 200 with a JSON array containing `member_id`, `name`, `phone`, `monthly_donation`, `is_active`, and `created_at` per row. Empty results return an empty array. | Queries `Members` with `is_active = 1` and maps positional fields from `SELECT *`. No explicit ordering, filtering by community, pagination, or authentication. Exceptions become HTTP 500 with `Internal server error`. |
| `POST /registerAdmin` | JSON object with `full_name`, `email`, `password`, and `community_name` | HTTP 200 with `{"message": "Admin registered successfully"}` | Checks field truthiness and returns 400 for missing or empty fields. Checks for an existing email and returns 409 when found. FastAPI can return 422 for a missing or invalid dictionary body. Unexpected failures roll back the transaction and return 500. |

Registration uses parameterized SQL. It looks up the email in `Admins`, inserts `full_name`, `email`, and `password_hash`, and retrieves the generated `admin_id` with `OUTPUT INSERTED.admin_id`. It then inserts the linked row into `Communities` and commits once. Both SQL handlers close their cursor and connection in `finally`. The repository contains no schema or migrations to verify column order, column types, uniqueness, or foreign keys.

`database.py` targets a hard-coded local SQL Server Express instance and the `CommunityApp` database. It uses ODBC Driver 17, Windows integrated authentication, and encryption with the server certificate trusted without normal validation. A local deployment requires the appropriate driver, server instance, Windows permissions, and schema. The repository has no Python dependency manifest, deployment configuration, or schema bootstrap.

## Frontend and backend integration

1. Registration validates the Flutter form and makes a JSON POST to `http://127.0.0.1:8000/registerAdmin`. The client treats HTTP 200 as success and uses the server's `detail` field for other statuses. The server returns no admin ID, community ID, or session credential, and the UI navigates to Home on success.
2. `ApiService.getMembers()` sends a GET to `/members` and converts the response through `Member.fromJson`. The dashboard, member list, and donor picker never call this method. The client assumes a non-null string phone, integer donation value, and Boolean active flag. SQL column types and serialization would need to match those assumptions.
3. Login, member writes, financial writes, dashboard totals, and reports have no corresponding server routes. Flutter's local data is shared across the dashboard and record screens through global objects and lists.

The client URL is fixed to loopback, which can address a backend on the same desktop but points back to the Android runtime on a phone or emulator. The Android debug and profile manifests declare Internet access, while the application's main manifest omits it. Plain HTTP also needs to be checked against Android cleartext rules. Web has two source-level integration issues: the API service imports unused `dart:ffi`, and FastAPI configures no CORS middleware for a Flutter dev server on a different origin.

## Findings that affect the main workflows

| Area | Finding and impact |
| --- | --- |
| Credentials | The backend writes the submitted password directly to `password_hash`. The Flutter client sends it over plain HTTP. Server-side password hashing and secure transport are needed before using real credentials. |
| Membership access | The member list route has no authentication or community filter and includes phone numbers. Account authentication, authorization, and community scoping are required for multi-community use. |
| Main member workflow | Add Member displays success without inserting. The existing member GET method has no screen caller. Together these leave Members empty and block donations on fresh installs. |
| Expense validation | The save action compares the amount with lifetime donations instead of available balance. It accepts zero and negative amounts and may throw on blank or invalid text. Multiple individually accepted expenses can take the balance below zero. |
| Financial consistency | Editing a donation permits zero and negative values. Deleting a donation or member can also reduce available balance below zero after related funds have been spent. Totals are modified separately from the source records, and there is no durable ledger. |
| Registration reliability | The backend only checks field truthiness. The pre-insert duplicate check depends on a database uniqueness constraint for concurrent registration, and the schema is absent from the repository. Flutter has no in-flight submission guard or catch for network or JSON decoding failures. |
| Report completeness | Weekly and Yearly are visual choices with no records, date windows, totals, or export. |
| Verification coverage | The existing widget test only exercises startup navigation. The database script exercises a connection and read when run manually. The repository contains no automated coverage for registration, member loading, or ledger rules. |

## Verification scope

- Reviewed all frontend application source files and the three backend Python files. Checked manifests, project configuration, and repository structure for platform and persistence context.
- Parsed all three Python files and imported the FastAPI app to confirm the registered routes.
- Ran `flutter test --no-pub` and stopped it after it produced no output or result. The Flutter widget test outcome remains unverified.
- SQL Server reads and writes were outside this verification run. Endpoint behavior involving database access is documented from source, and database contents and constraints remain unverified.
